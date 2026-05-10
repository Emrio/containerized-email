# Containerized email infrastructure

## Testing

This project aims to maximize test coverage.

```bash
# Deletes all previous volume data, including mailboxes and TLS certificates!
$ ./scripts/test.sh
```

## Setup

```bash
$ mkdir -p volumes/certs volumes/dkim
$ openssl req -x509 -newkey rsa:2048 -nodes -days 365 \
  -keyout volumes/certs/key.pem \
  -out volumes/certs/cert.pem \
  -subj "/CN=email.x.org" \
  -addext "subjectAltName=DNS:mx1.x.org,DNS:mx1-trusted.x.org,DNS:mx1-internal.x.org,DNS:imap.x.org"
$ openssl genrsa -out volumes/dkim/x.org.mail.key 2048
$ docker compose up -d --build --wait
```

## Usage

Send an email:

```bash
$ docker compose run --rm tester swaks --to test@x.org --from sender@test.com \
                                       --server mx1-trusted.x.org --port 25 \
                                       --header "Subject: Hello world!" \
                                       --body "This is a test email sent using swaks."
```

Fetch inbox:

```bash
$ docker compose run --rm tester curl -s "imap://imap.x.org:143/INBOX" \
                                      --user "test@x.org:testpassword" \
                                      --ssl-reqd --insecure \
                                      -X "SEARCH HEADER Subject Hello"
```

Fetch a specific email by index:

```bash
$ docker compose run --rm tester curl -s "imap://imap.x.org:143/INBOX;MAILINDEX=1" \
                                      --user "test@x.org:testpassword" \
                                      --ssl-reqd --insecure
```

## TODO

- Backup and restore mail data
- envsubst / .env wiring (hostname, domain name, passwords, etc.)
- Blacklist
- Monitoring, logging, telemetry
- CI/CD tests + publish images (daily?) + deployment on prod?
- Production LE cert management
- Handle Xorg business logic: homonyms, mailing lists, canonical aliases, header filtering, google workspace delivery, mailman, failover mail servers, existing db drivers, bounce handling, poison, honeypot, etc.

## Questions

- Is it OK to disable chroot in Postfix in a containerized environment?
- Schedule clamav database updates manually?
- Webmail interface?
- Bayesian spam filtering?
- Local users / LMTP support?
- Catch-all? Undelivered mail handling / return to sender?
- SRS?
