# Containerized email infrastructure

## Setup

Create self-signed TLS certificate for Postfix and Dovecot:

```bash
$ openssl req -x509 -newkey rsa:2048 -nodes -days 365 \
  -keyout volumes/certs/key.pem \
  -out volumes/certs/cert.pem \
  -subj "/CN=email.x.org" \
  -addext "subjectAltName=DNS:mx1.x.org,DNS:imap.x.org"
```
