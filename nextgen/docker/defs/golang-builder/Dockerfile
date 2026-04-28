FROM golang:1.20.5


RUN groupadd -r --gid 1000  gopher \
    && useradd -r -m -d /opt/gopher -s /bin/bash -g gopher gopher --uid 1000


USER gopher
