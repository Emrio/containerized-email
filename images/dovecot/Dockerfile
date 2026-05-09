FROM debian:bookworm-slim

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update \
  && apt-get install -y --no-install-recommends dovecot-imapd dovecot-mysql \
  && apt-get clean \
  && rm -rf /var/lib/apt/lists/*

RUN groupadd -g 5000 vmail \
  && useradd -u 5000 -g vmail -s /sbin/nologin vmail

COPY dovecot.conf /etc/dovecot/dovecot.conf
COPY dovecot-sql.conf.ext /etc/dovecot/dovecot-sql.conf.ext

EXPOSE 143

CMD ["/usr/sbin/dovecot", "-F"]
