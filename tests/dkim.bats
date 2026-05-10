@test "authenticated submission is DKIM-signed" {
  run swaks --to test@x.org --from test@x.org \
            --server mx1-trusted.x.org --port 587 \
            --auth PLAIN --auth-user test@x.org --auth-password testpassword \
            --tls --hide-all
  [ "$status" -eq 0 ]

  sleep 2

  run curl -s "imap://imap.x.org:143/INBOX" \
       --user "test@x.org:testpassword" \
       --ssl-reqd --insecure \
       -X "SEARCH HEADER From test@x.org"
  [ "$status" -eq 0 ]

  MSGNUM=$(echo "$output" | grep -oE '\* SEARCH [0-9]+' | grep -oE '[0-9]+$' | tail -1)
  [ -n "$MSGNUM" ]

  run curl -s "imap://imap.x.org:143/INBOX;MAILINDEX=${MSGNUM}" \
       --user "test@x.org:testpassword" \
       --ssl-reqd --insecure
  [ "$status" -eq 0 ]
  [[ "$output" == *"DKIM-Signature"* ]]
}

@test "mail from internal network is DKIM-signed without auth" {
  run swaks --to test@x.org --from noreply@x.org \
            --server mx1-internal.x.org --port 25 \
            --header "Subject: internal-dkim-test" \
            --body "Password reset from webserver" \
            --hide-all
  [ "$status" -eq 0 ]

  sleep 2

  run curl -s "imap://imap.x.org:143/INBOX" \
       --user "test@x.org:testpassword" \
       --ssl-reqd --insecure \
       -X "SEARCH HEADER Subject internal-dkim-test"
  [ "$status" -eq 0 ]

  MSGNUM=$(echo "$output" | grep -oE '\* SEARCH [0-9]+' | grep -oE '[0-9]+$' | tail -1)
  [ -n "$MSGNUM" ]

  run curl -s "imap://imap.x.org:143/INBOX;MAILINDEX=${MSGNUM}" \
       --user "test@x.org:testpassword" \
       --ssl-reqd --insecure
  [ "$status" -eq 0 ]
  [[ "$output" == *"DKIM-Signature"* ]]
}

@test "unauthenticated inbound mail is not DKIM-signed by us" {
  run swaks --to test@x.org --from sender@test.com \
            --server mx1-trusted.x.org --port 25 \
            --header "Subject: no-dkim-test" \
            --body "inbound mail should not be re-signed" \
            --hide-all
  [ "$status" -eq 0 ]

  sleep 2

  run curl -s "imap://imap.x.org:143/INBOX" \
       --user "test@x.org:testpassword" \
       --ssl-reqd --insecure \
       -X "SEARCH HEADER Subject no-dkim-test"
  [ "$status" -eq 0 ]

  MSGNUM=$(echo "$output" | grep -oE '\* SEARCH [0-9]+' | grep -oE '[0-9]+$' | tail -1)
  [ -n "$MSGNUM" ]

  run curl -s "imap://imap.x.org:143/INBOX;MAILINDEX=${MSGNUM}" \
       --user "test@x.org:testpassword" \
       --ssl-reqd --insecure
  [ "$status" -eq 0 ]
  [[ "$output" != *"DKIM-Signature"* ]]
}
