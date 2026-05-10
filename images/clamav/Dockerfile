FROM alpine:3.21

RUN apk add --no-cache clamav clamav-daemon

COPY clamd.conf /etc/clamav/clamd.conf
RUN mkdir -p /run/clamav && \
    chown clamav:clamav /run/clamav /var/lib/clamav

EXPOSE 3310

COPY docker-entrypoint.sh /usr/local/bin/docker-entrypoint.sh
ENTRYPOINT ["docker-entrypoint.sh"]
