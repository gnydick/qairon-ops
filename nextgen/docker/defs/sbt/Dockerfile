FROM sbtscala/scala-sbt:openjdk-8u342_1.8.1_2.12.17

# add secret sauce

RUN groupadd -r --gid 1000  jenkins \
    && useradd -r -m -s /bin/bash -g jenkins jenkins --uid 1000

WORKDIR /home/jenkins
USER jenkins