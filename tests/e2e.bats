setup_file() {
  # Send a full message (not --quit-after RCPT) so it actually gets delivered
  swaks --to test@x.org --from sender@test.com \
        --server mx1-trusted.x.org --port 25 \
        --header "Subject: e2e-test" \
        --body "Hello from e2e test" \
        --hide-all

  # Send a message via alias — should land in test@x.org's mailbox
  swaks --to alias@x.org --from sender@test.com \
        --server mx1-trusted.x.org --port 25 \
        --header "Subject: alias-test" \
        --body "Hello via alias" \
        --hide-all

  # Give Postfix time to deliver to the maildir
  sleep 2
}

@test "mail appears in INBOX after delivery" {
  run curl -s imap://imap.x.org:143 \
       --user "test@x.org:testpassword" \
       --ssl-reqd --insecure \
       -X "SELECT INBOX"
  [ "$status" -eq 0 ]
  [[ "$output" == *"EXISTS"* ]]
}

@test "mail content is correct" {
  run curl -s "imap://imap.x.org:143/INBOX" \
       --user "test@x.org:testpassword" \
       --ssl-reqd --insecure \
       -X "SEARCH HEADER Subject e2e-test"
  [ "$status" -eq 0 ]

  MSGNUM=$(echo "$output" | grep -oE '\* SEARCH [0-9]+' | grep -oE '[0-9]+$' | head -1)
  [ -n "$MSGNUM" ]

  run curl -s "imap://imap.x.org:143/INBOX;MAILINDEX=${MSGNUM}" \
       --user "test@x.org:testpassword" \
       --ssl-reqd --insecure
  [ "$status" -eq 0 ]
  [[ "$output" == *"e2e-test"* ]]
}

@test "alias mail is delivered to target mailbox" {
  run curl -s "imap://imap.x.org:143/INBOX" \
       --user "test@x.org:testpassword" \
       --ssl-reqd --insecure \
       -X "SEARCH HEADER Subject alias-test"
  [ "$status" -eq 0 ]

  MSGNUM=$(echo "$output" | grep -oE '\* SEARCH [0-9]+' | grep -oE '[0-9]+$' | head -1)
  [ -n "$MSGNUM" ]

  run curl -s "imap://imap.x.org:143/INBOX;MAILINDEX=${MSGNUM}" \
       --user "test@x.org:testpassword" \
       --ssl-reqd --insecure
  [ "$status" -eq 0 ]
  [[ "$output" == *"alias-test"* ]]
}
