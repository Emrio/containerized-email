#!/bin/sh
set -e

mkdir -p volumes/certs
openssl req -x509 -newkey rsa:2048 -nodes -days 365 \
  -keyout volumes/certs/key.pem \
  -out volumes/certs/cert.pem \
  -subj "/CN=email.x.org" \
  -addext "subjectAltName=DNS:mx1.x.org,DNS:imap.x.org"

docker compose up -d --wait --build
docker compose run --rm tester bats /tests/
EXIT_CODE=$?

docker compose down -v
rm -rf volumes/certs

exit $EXIT_CODE
