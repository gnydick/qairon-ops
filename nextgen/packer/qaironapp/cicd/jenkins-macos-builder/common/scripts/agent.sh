#!/bin/bash

# $JENKINS_URL and $JENKINS_NODE_NAME should be set preliminarily
# also put secret value into $JENKINS_BIN/.jenkins_secret

JENKINS_URL=
JENKINS_NODE_NAME=

JENKINS_HOME=/Users/jenkins
JENKINS_BIN=$JENKINS_HOME/bin
JENKINS_JNLP_URL=$JENKINS_URL/computer/$JENKINS_NODE_NAME/jenkins-agent.jnlp
JENKINS_WORKDIR=$JENKINS_HOME/root_dir


curl -s -o $JENKINS_BIN/agent.jar $JENKINS_URL/jnlpJars/agent.jar

java \
-XX:MaxRAMPercentage=30.0 \
-XX:+UseG1GC -jar \
${JENKINS_BIN}/agent.jar \
-jnlpUrl ${JENKINS_JNLP_URL} \
-secret @$JENKINS_BIN/.jenkins_secret \
-workDir $JENKINS_WORKDIR
