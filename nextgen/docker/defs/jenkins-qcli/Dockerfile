FROM python:3.9.2 as base

COPY --chown=1000:1000 resources/ /root/.

RUN pip install qairon_qcli==1.2.5




FROM python:3.9.2 as jenkins-qcli
RUN apt-get update
RUN apt-get install -y jq make zip rsync
RUN groupadd -r --gid 1000  jenkins
RUN useradd -r -m -s /bin/bash -g jenkins jenkins --uid 1000
COPY --from=base /usr/local/ /usr/local/
WORKDIR /home/jenkins
USER jenkins
