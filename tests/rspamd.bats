@test "GTUBE spam is rejected" {
  run swaks --to test@x.org --from sender@test.com \
            --server mx1.x.org --port 25 \
            --body "XJS*C4JDBQADN1.NSBN3*2IDNEN*GTUBE-STANDARD-ANTI-UBE-TEST-EMAIL*C.34X" \
            --hide-all
  [ "$status" -ne 0 ]
}

@test "clean mail passes filter" {
  run swaks --to test@x.org --from sender@test.com \
            --server mx1-trusted.x.org --port 25 \
            --body "This is a normal clean message." \
            --hide-all
  [ "$status" -eq 0 ]
}

@test "first delivery from unknown sender is greylisted" {
  run swaks --to test@x.org --from greytest@external.com \
            --server mx1.x.org --port 25 \
            --body "greylist probe"
  [ "$status" -ne 0 ]
  [[ "$output" == *"451"* ]]
}

@test "delivered mail is stamped with rspamd result header" {
  run swaks --to test@x.org --from sender@test.com \
            --server mx1-trusted.x.org --port 25 \
            --header "Subject: rspamd-header-test" \
            --body "Checking for rspamd headers." \
            --hide-all
  [ "$status" -eq 0 ]

  sleep 2

  run curl -s "imap://imap.x.org:143/INBOX" \
       --user "test@x.org:testpassword" \
       --ssl-reqd --insecure \
       -X "SEARCH HEADER Subject rspamd-header-test"
  [ "$status" -eq 0 ]
  [[ "$output" == *"SEARCH"* ]]

  # Extract the message sequence number from the SEARCH result and fetch it
  MSGNUM=$(echo "$output" | grep -oE '\* SEARCH [0-9]+' | grep -oE '[0-9]+$' | head -1)
  [ -n "$MSGNUM" ]

  run curl -s "imap://imap.x.org:143/INBOX;MAILINDEX=${MSGNUM}" \
       --user "test@x.org:testpassword" \
       --ssl-reqd --insecure
  [ "$status" -eq 0 ]
  [[ "$output" == *"X-Spam-Status"* ]]
}
