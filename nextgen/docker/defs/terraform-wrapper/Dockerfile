FROM amazonlinux:2 as installer
ARG EXE_FILENAME=awscli-exe-linux-x86_64.zip
ARG TF_FILENAME=terraform_1.2.6_linux_amd64.zip



RUN curl "https://awscli.amazonaws.com/$EXE_FILENAME" -o $EXE_FILENAME
RUN yum update -y \
  && yum install -y unzip \
  && unzip $EXE_FILENAME \
  # The --bin-dir is specified so that we can copy the
  # entire bin directory from the installer stage into
  # into /usr/local/bin of the final stage without
  # accidentally copying over any other executables that
  # may be present in /usr/local/bin of the installer stage.
  && ./aws/install --bin-dir /aws-cli-bin/

RUN curl "https://releases.hashicorp.com/terraform/1.2.6/$TF_FILENAME" -o $TF_FILENAME && \
    unzip $TF_FILENAME

FROM amazonlinux:2

RUN yum update -y \
  && yum install -y less groff tar file \
  && yum clean all
COPY --from=installer /usr/local/aws-cli/ /usr/local/aws-cli/
COPY --from=installer /aws-cli-bin/ /usr/local/bin/
COPY --from=installer terraform /usr/local/bin/


RUN yum install -y shadow-utils git
RUN groupadd -r --gid 1000  jenkins
RUN useradd -r -m -s /bin/bash -g jenkins jenkins --uid 1000

WORKDIR /home/jenkins
USER jenkins

