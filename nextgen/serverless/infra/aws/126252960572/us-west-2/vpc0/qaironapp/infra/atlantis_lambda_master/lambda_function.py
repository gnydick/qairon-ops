from controllers import CLIController, IterableOutputController
import json
import re
import boto3

secret_name = "bitbucket-hook-authentication-token20230117123047854500000001"
region_name = "us-west-2"

skip_events = ["pullrequest:updated", "pullrequest:created", "pullrequest:fulfilled"]

def lambda_handler(event, context):
    if event["headers"]["X-Event-Key"] in skip_events:
        return {"statusCode": 200, "body": "This event should be skipped"}
    if "token" not in event['queryStringParameters'].keys():
        return {"statusCode": 400, "body": "Auth token for bitbucket not found, please provide token"}
    session = boto3.session.Session()
    secrets_client = session.client(
        service_name='secretsmanager',
        region_name=region_name)
    secret_value = secrets_client.get_secret_value(SecretId=secret_name)['SecretString']
    if event["queryStringParameters"]["token"] != secret_value:
        return {"statusCode": 400, "body": "Incorrect bitbucket authentication token, permission denied!"}

    lambda_client = boto3.client('lambda')
    request_body = json.loads(event['body'])

    # skip if comment created by Automation User
    user = request_body["comment"]["user"]["nickname"]
    if user == "qairon Infra Platform":
        return {"statusCode": 200, "body": "This comment has been created by qairon Infra Platform user, skipping...."}
    comment = request_body["comment"]["content"]["raw"]

    if "-d" in comment:
        path = comment.split('-d')[1]
        account_id = re.findall(r'\d{12}', path)[0]

        # we use -d for choosing specific atlantis, "atlantis unlock" command should be without additional keys.
        if "atlantis unlock" in comment:
            request_body["comment"]["content"]["raw"] = "atlantis unlock"
            request_body["comment"]["content"]["html"] = "<p>atlantis unlock</p>"
            event["body"] = json.dumps(request_body)

    # retrieve available atlantis deployments from qairon
    atlantis_deployments = []
    ioc = IterableOutputController(atlantis_deployments)
    qcli = CLIController(ioc)
    # query by 2 filters
    # 1. deployment based on "qaironapp:automation:atlantis" service
    # 2. tag is "default"
    query = '[{"name":"service_id", "op":"eq", "val":"qaironapp:automation:atlantis"},{"name":"tag", "op":"eq", "val":"default"}]'

    qcli.query('deployment', query=query)

    # retrieve needed deployment ID by account ID from query results
    atlantis_deployments_dict = [json.loads(i) for i in atlantis_deployments]
    atlantis_deployment = next((x for x in atlantis_deployments_dict if account_id in x['id']), None)

    if not atlantis_deployment:
        return {"statusCode": 400,
                "body": f"Something is wrong with atlantis setup for {account_id} account id environment. Amount of deployments for {account_id} account:{len(atlantis_deployments)}"}

    arn = f'arn:aws:lambda:us-west-2:{account_id}:function:atlantis_trigger_slave'

    event["body"] = event["body"].encode('ascii', 'ignore').decode()

    try:
        response = lambda_client.invoke(FunctionName=arn,
                                        InvocationType='RequestResponse',
                                        Payload=json.dumps(event))
        result = json.loads(response.get('Payload').read())
        return result
    except Exception as ex:
        print(ex)
        return {"statusCode": 400,
                "body": f"Something is wrong with atlantis slave function for {account_id} account id environment. Error text is in DataDog"}


