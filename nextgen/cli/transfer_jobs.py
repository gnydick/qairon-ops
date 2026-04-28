#!/usr/bin/env python
import os
from subprocess import Popen, PIPE, STDOUT, run
from xml.etree.ElementTree import XML, fromstring

username = ''
key = ''
with open("api.princ") as userfile:
    username = userfile.read()
    username.strip()
    userfile.close()

with open("api.key") as keyfile:
    key = keyfile.read()
    key.strip()
    keyfile.close()

download_client = 'java -jar jenkins-cli.jar -s http://jenkins.infra.qairon.com:8080 -auth %s:%s' % (username, key)
upload_client = 'java -jar jenkins-cli.jar -s http://jenkins-default.qairon-cicd.svc.cluster.local:8080'

process = Popen(['mkdir', '-p', 'jobs'])
process.wait()


def get_job(path=None, action="get-job", use_text=True):
    args = download_client.split()
    args.append(action)
    if path:
        args.append(path)
    stuff = run(args, text=use_text, stdout=PIPE)
    return stuff


def get_list(path=None, action="get-job"):
    args = download_client.split()
    args.append(action)
    if path:
        args.append(path)
    stuff = Popen(args, stdout=PIPE)
    stuff.wait()
    return stuff


def put_job(path, stuff, action="create-job"):
    args = upload_client.split()
    args.append(action)
    args.append(path)

    p = run(args, text=True, input=stuff)
    return p


def dive(parent=None):
    job_dir = 'jobs'
    url_path = ''
    if parent:
        job_dir = '/'.join([job_dir, parent])
        url_path = url_path + '/' + parent

    jobs = get_list(url_path, 'list-jobs').stdout.readlines()

    for job_title in jobs:
        job_name = job_title.strip().decode()
        url_job_name = job_name
        if parent:
            url_job_name = '%s/%s' % (parent, job_name)
        print(job_name)

        stuff = get_job(url_job_name)
        xml = stuff.stdout

        job = fromstring(xml)
        if job.tag == 'com.cloudbees.hudson.plugins.folder.Folder':
            # create local directory
            run(['mkdir', '-p', '%s/%s' % (job_dir, job_name)])

            # create remote directory
            put_job(url_job_name, xml)
            dive(url_job_name)
        else:
            with open('%s/%s.xml' % (job_dir, job_name), 'w') as config:
                # write local job
                config.write(xml)

            # create remote job
            put_job(url_job_name, xml)


dive()
