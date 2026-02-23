FROM alpine:3.23

RUN apk add --no-cache \
    bind-tools \
    dcron \
    curl \
    tzdata \
    bash

RUN mkdir -p /usr/local/bin /var/state

COPY check-dns.sh /usr/local/bin/
COPY entrypoint.sh /usr/local/bin/

RUN chmod +x /usr/local/bin/check-dns.sh /usr/local/bin/entrypoint.sh

ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
