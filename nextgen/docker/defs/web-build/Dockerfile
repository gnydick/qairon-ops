FROM debian:stretch-slim

ARG ART_BUILD_USER=build
ARG ART_BUILD_PASSWORD
ARG EGO_VAULT_ROLE_ID
ARG EGO_VAULT_SECRET_ID

ENV NODE_VERSION_MAJOR=16 \
    NPMAUTH_VERSION="npmauth-v0.0.4"

RUN set -ex \
    && apt-get update \

    # install basic utils
    && apt-get install -y \
    git \
    curl \
    jq \
    bash \
    gawk \
    sed \
    grep \
    bc \

    # install cypress dependencies
    libgtk2.0-0 \
    libgtk-3-0 \
    libnotify-dev \
    libgconf-2-4 \
    libnss3 \
    libxss1 \
    libasound2 \
    libxtst6 \
    xauth \
    xvfb \
    procps \

    # install nodejs
    && curl -sL https://deb.nodesource.com/setup_${NODE_VERSION_MAJOR}.x | bash - \
    && apt-get install -y nodejs \
    && node -v \
    && npm -v \

    # clean up
    && rm -rf /var/lib/apt/lists/* \

    # install yarn package manager
    && npm install -g yarn \
    && yarn -v \

    # get bitbucket user credentials
    && VAULT_TOKEN=$(curl --request POST --data "{\"role_id\":\"$EGO_VAULT_ROLE_ID\", \"secret_id\":\"$EGO_VAULT_SECRET_ID\"}" https://vault.qairon.com/v1/auth/approle/login | jq .auth.client_token | tr -d '"') \
    && BITBUCKET_APP_PASSWORD=$(curl --header "X-Vault-Token:${VAULT_TOKEN}" https://vault.qairon.com/v1/cicd/bitbucket | jq .data.BITBUCKET_APP_PASSWORD | tr -d '"') \
    && BITBUCKET_USER=$(curl --header "X-Vault-Token:${VAULT_TOKEN}" https://vault.qairon.com/v1/cicd/bitbucket | jq .data.BITBUCKET_USER | tr -d '"') \

    # clone and install npmauth
    && git clone -b ${NPMAUTH_VERSION} --single-branch https://${BITBUCKET_USER}:${BITBUCKET_APP_PASSWORD}@bitbucket.org/imvu/npmauth.git /usr/lib/npmauth \
    && cd /usr/lib/npmauth \
    && yarn global add file:$PWD \
    && cd -
