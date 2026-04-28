FROM 126252960572.dkr.ecr.us-west-2.amazonaws.com/openjdk:11.0.4-jdk

ARG AWS_FILENAME=awscli-exe-linux-x86_64.zip

RUN apt update && apt install make automake zip unzip jq -y





RUN curl "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o $AWS_FILENAME \
    && unzip $AWS_FILENAME \
      # The --bin-dir is specified so that we can copy the
      # entire bin directory from the installer stage into
      # into /usr/local/bin of the final stage without
      # accidentally copying over any other executables that
      # may be present in /usr/local/bin of the installer stage.
      && ./aws/install

RUN groupadd -r --gid 1000  jenkins
RUN useradd -r -m -s /bin/bash -g jenkins jenkins --uid 1000
WORKDIR /home/jenkins
USER jenkins