import requests


def lambda_handler(event, context):
    data = event['body'].encode('utf-8')
    headers = {
        "Content-Type": "application/json",
        "User-Agent": "LambdaProxy",
        "X-Event-Key": event['headers']['X-Event-Key'],
        "X-Request-UUID": event['headers']['X-Request-UUID']
    }

    url = "https://atlantis.int.de.imvu.gen2.ops.tl/events"

    response = requests.post(url, data=data, headers=headers)

    return {
        "statusCode": response.status_code,
        "body": response.text + response.reason + "Atlantis from: int (DE team)"
    }
