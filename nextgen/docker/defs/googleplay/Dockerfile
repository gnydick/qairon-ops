FROM python:3.9.2

RUN mkdir -p /opt/googleplay-user
WORKDIR /opt/googleplay-user

ARG EXE_FILENAME=awscli-exe-linux-x86_64.zip
RUN curl "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o $EXE_FILENAME
RUN unzip $EXE_FILENAME && ./aws/install

COPY requirements.txt .
COPY google_play.py .
RUN pip install -qr requirements.txt

RUN useradd -m -d /home/jenkins jenkins
RUN chown -R jenkins:jenkins /opt/googleplay-user