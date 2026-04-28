FROM alpine:3.14

ENV PACKER_VERSION=1.8.0
ENV PACKER_SHA256SUM=d2717af4d728cd9034c7a3bb2c6eac384d772bae78d856413b14742a0ca28a1c

RUN apk add --update git bash wget openssl && rm /var/cache/apk/*

ADD https://releases.hashicorp.com/packer/${PACKER_VERSION}/packer_${PACKER_VERSION}_linux_amd64.zip ./
ADD https://releases.hashicorp.com/packer/${PACKER_VERSION}/packer_${PACKER_VERSION}_SHA256SUMS ./

RUN sed -i '/.*linux_amd64.zip/!d' packer_${PACKER_VERSION}_SHA256SUMS \
    && sha256sum -cs packer_${PACKER_VERSION}_SHA256SUMS \
    && unzip packer_${PACKER_VERSION}_linux_amd64.zip -d /bin \
    && rm -f packer_${PACKER_VERSION}_linux_amd64.zip
