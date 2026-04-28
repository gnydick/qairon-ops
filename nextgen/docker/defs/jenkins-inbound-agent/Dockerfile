FROM jenkins/inbound-agent:4.13.3-1-jdk17
USER root

RUN apt update
RUN apt upgrade -y
RUN apt-get install -y curl \
    jq \
    httpie \
    unzip \
    wget \
    rsync

USER jenkins
