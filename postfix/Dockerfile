FROM debian:bookworm-slim

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update \
  && apt-get install -y --no-install-recommends postfix \
  && apt-get clean \
  && rm -rf /var/lib/apt/lists/*

EXPOSE 25 465 587

CMD ["/usr/sbin/postfix", "start-fg"]
