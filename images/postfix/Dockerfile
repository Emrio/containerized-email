FROM debian:bookworm-slim

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update \
  && apt-get install -y --no-install-recommends postfix postfix-mysql \
  && apt-get clean \
  && rm -rf /var/lib/apt/lists/*

RUN groupadd -g 5000 vmail \
  && useradd -u 5000 -g vmail -s /sbin/nologin vmail \
  && mkdir -p /var/mail/vhosts \
  && chown vmail:vmail /var/mail/vhosts

RUN usermod -aG vmail postfix

COPY main.cf /etc/postfix/main.cf
COPY master.cf /etc/postfix/master.cf
COPY mysql-virtual-domains.cf    /etc/postfix/mysql-virtual-domains.cf
COPY mysql-virtual-mailboxes.cf  /etc/postfix/mysql-virtual-mailboxes.cf
COPY mysql-virtual-aliases.cf    /etc/postfix/mysql-virtual-aliases.cf

EXPOSE 25 587

CMD ["/usr/lib/postfix/sbin/master", "-d", "-c", "/etc/postfix"]
