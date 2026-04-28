import requests
import boto3
import base64

secret_name = "bitbucket-hook-authentication-token20230111153720009800000001"
region_name = "us-west-2"



def lambda_handler(event, context):
    print(event)
    jenkins_url = "jenkins.infra.qairon.com"

    path = event['path'][9:]  # remove /jenkins from path
    event["headers"]["Host"] = jenkins_url
    url = f"https://{jenkins_url}/" + path

    if path == "bitbucket-hook/":
        if "token" not in event['queryStringParameters'].keys():
            return {
                "statusCode": 400,
                "body": "Auth token for bitbucket not found, please provide token"}
        session = boto3.session.Session()
        client = session.client(
            service_name='secretsmanager',
            region_name=region_name)
        secret_value = client.get_secret_value(SecretId=secret_name)['SecretString']
        if event['queryStringParameters']["token"] != secret_value:
            return {
                "statusCode": 400,
                "body": "Incorrect bitbucket authentication token, permission denied!"}

    response = requests.post(url, data=event['body'].encode('utf-8'), headers=event["headers"])

    return {
        "statusCode": response.status_code,
        "body": response.text + response.reason}
