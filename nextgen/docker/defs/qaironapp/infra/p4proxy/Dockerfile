FROM opensuse/leap:15.3

RUN groupadd -r --gid 2048  p4proxy && \
    useradd -m -s /bin/bash -g p4proxy p4proxy --uid 2048 && \
    mkdir -p /home/p4proxy/bin && \
    mkdir /var/proxyroot && \
    chmod 2755 /home/p4proxy/bin /var/proxyroot && \
    chown p4proxy:p4proxy /home/p4proxy/bin /var/proxyroot

    

ADD p4p /home/p4proxy/bin
USER p4proxy

