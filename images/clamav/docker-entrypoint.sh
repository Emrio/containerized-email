#!/bin/sh
set -e

# Download/update virus database if not already present
if [ ! -f /var/lib/clamav/main.cvd ] && [ ! -f /var/lib/clamav/main.cld ]; then
  freshclam --quiet
fi

exec clamd
