import requests


def lambda_handler(event, context):
    jenkins_url = "jenkins.dev.qairon.com"

    path = event['path'][9:]  # remove /jenkins from path
    event["headers"]["Host"] = jenkins_url
    url = f"https://{jenkins_url}/" + path

    if path == "bitbucket-hook/":
        if "token" not in event['queryStringParameters'].keys():
            return {
                "statusCode": 400,
                "body": "Auth token for bitbucket not found, please provide token"}

    response = requests.post(url, data=event['body'].encode('utf-8'), headers=event["headers"])

    return {
        "statusCode": response.status_code,
        "body": response.text + response.reason}