#!/bin/sh
set -e

docker compose down -v

mkdir -p volumes/certs volumes/dkim
openssl req -x509 -newkey rsa:2048 -nodes -days 365 \
  -keyout volumes/certs/key.pem \
  -out volumes/certs/cert.pem \
  -subj "/CN=email.x.org" \
  -addext "subjectAltName=DNS:mx1.x.org,DNS:mx1-trusted.x.org,DNS:mx1-internal.x.org,DNS:imap.x.org"
openssl genrsa -out volumes/dkim/x.org.mail.key 2048

docker compose up -d --wait --build
sleep 2 # Replace with proper health checks in the future

docker compose run --rm tester bats /tests/
EXIT_CODE=$?

docker compose down -v
rm -rf volumes/certs

exit $EXIT_CODE
