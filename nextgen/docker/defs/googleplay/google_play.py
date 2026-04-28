"""This Python3 script is used to upload a new .aab bundle to the play store. The execution of this Python script
    occurs through an AWS Lambda which is invoked when a new file is uploaded to the relevant S3 buckets"""

import boto3
import google.oauth2
import googleapiclient.discovery
import googleapiclient.http
import os
import socket
import sys
import tempfile

# globals
# scopes for oauth
SCOPES = ['https://www.googleapis.com/auth/androidpublisher']
# singleton for google api client
google_service = None


def get_service_account_credentials(secret_arn):
    client = boto3.client('secretsmanager')
    secret = client.get_secret_value(SecretId=secret_arn)
    return secret['SecretString']


def download_service_account_credentials(secret_arn):
    fp = tempfile.NamedTemporaryFile(mode="w", delete=False)
    filename = fp.name
    fp.write(get_service_account_credentials(secret_arn))
    fp.close()
    return filename


def get_google_service(credentials_file):
    global google_service
    if not google_service:
        # Create a credentials object and create a service object using the credentials object
        socket.setdefaulttimeout(300)  # 5 minutes, for media upload
        credentials = google.oauth2.service_account.Credentials.from_service_account_file(credentials_file, scopes=SCOPES)
        google_service = googleapiclient.discovery.build('androidpublisher', 'v3', credentials=credentials, cache_discovery=False)
    return google_service


def create_edit(service, package_name):
    edit_request = service.edits().insert(body={}, packageName=package_name)
    result = edit_request.execute()
    return result['id']


def delete_edit(service, package_name, edit_id):
    edit_request = service.edits().delete(packageName=package_name, editId=edit_id)
    result = edit_request.execute()


def list_tracks(service, package_name):
    edit_id = create_edit(service, package_name)
    tracks = service.edits().tracks().list(editId=edit_id, packageName=package_name).execute()
    print(tracks)
    delete_edit(service, package_name, edit_id)

def upload(service, aab_file, package_name, track):

    edit_id = create_edit(service, package_name)

    # Create a request to upload the app bundle
    # see https://github.com/googleapis/google-api-python-client/blob/main/docs/media.md for resumable media if there are upload issues
    bundle_response = None
    try:
        media = googleapiclient.http.MediaFileUpload(aab_file, mimetype='application/octet-stream', resumable=True)
        request = service.edits().bundles().upload(
            editId=edit_id,
            packageName=package_name,
            media_body=media)
        while bundle_response is None:
            status, bundle_response = request.next_chunk()
            if status:
                print(f'Uploaded {int(status.progress() * 100)}%')
        print("Upload Complete!")
    except Exception as err:
        print(f"[google_play.py] There was an error while uploading a new version of {package_name}")
        raise err

    print(f"[google_play.py] Version code {bundle_response['versionCode']} has been uploaded")

    track_response = service.edits().tracks().update(
        editId=edit_id,
        track=track,
        packageName=package_name,
        body={u'releases': [{
            u'versionCodes': [str(bundle_response['versionCode'])],
            u'status': u'completed',
        }]}
    ).execute()

    print(f"[google_play.py] The bundle has been committed to the {track} track {track_response}")

    submit_for_review = False
    commit_request = service.edits().commit(
        editId=edit_id,
        packageName=package_name,
        changesNotSentForReview=submit_for_review
    ).execute()

    print(f"[google_play.py] Edit {commit_request['id']} has been committed")
    print(f"[google_play.py] Version code {bundle_response['versionCode']} has been uploaded from {aab_file}.\nEdit {commit_request['id']} has been committed")


def main():
    import argparse

    parser = argparse.ArgumentParser()
    parser.add_argument("-p", "--package-name", required=True)
    parser.add_argument("-a", "--aab-file")
    parser.add_argument("-c", "--credentials")
    parser.add_argument("--list-tracks", action="store_true")
    parser.add_argument("-s", "--secret-arn")
    parser.add_argument("-t", "--track")
    parser.add_argument("-u", "--upload", action="store_true")
    args = parser.parse_args()

    delete_credentials_file = False
    # install the credentials file from AWS if requested, otherwise use local file
    if args.secret_arn:
        delete_credentials_file = True
        credentials_file = download_service_account_credentials(args.secret_arn)
    else:
        credentials_file = args.credentials

    service = get_google_service(credentials_file)
    if args.list_tracks:
        list_tracks(service, args.package_name)
    if args.upload:
        upload(service, args.aab_file, args.package_name, args.track)

    if delete_credentials_file:
        os.remove(credentials_file)


if __name__ == '__main__':
    sys.exit(main())
