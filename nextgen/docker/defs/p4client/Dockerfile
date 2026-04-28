FROM ubuntu:bionic

WORKDIR /opt/p4client
ENV PATH="$PATH:/opt/p4client"

ARG ARTIFACTORY_USER
ARG P4_CLIENT_FILENAME=helix-core-server.tgz

RUN --mount=type=secret,id=ARTIFACTORY_USER \
    --mount=type=secret,id=ARTIFACTORY_PASSWORD \
    apt  update -y && \
    apt install -y curl jq python3 python3-pip unzip && \
    curl "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o awscliv2.zip && \
    unzip -q awscliv2.zip && \
    ./aws/install && \
    rm awscliv2.zip && \
    curl "https://qairon.jfrog.io/artifactory/nextgen/docker/defs/p4client/helix-core-server.tgz" -o $P4_CLIENT_FILENAME -u  $ARTIFACTORY_USER:$(cat /run/secrets/ARTIFACTORY_PASSWORD) && \
    tar -zxvf $P4_CLIENT_FILENAME && \
    rm -rf $P4_CLIENT_FILENAME && \
    groupadd -r --gid 1000 p4client && \
    useradd -r -m -s /bin/bash -g p4client p4client --uid 1000

USER p4client