@test "SMTP offers STARTTLS" {
  run swaks --to test@x.org --from sender@test.com \
            --server mx1.x.org --port 25 \
            --tls \
            --quit-after RCPT --hide-all
  [ "$status" -eq 0 ]
}

@test "IMAP STARTTLS works on port 143" {
  run curl -s imap://imap.x.org:143 \
       --user "test@x.org:testpassword" \
       --ssl-reqd --insecure \
       -X "SELECT INBOX"
  [ "$status" -eq 0 ]
}

@test "IMAPS works on port 993" {
  run curl -s imaps://imap.x.org:993 \
       --user "test@x.org:testpassword" \
       --insecure \
       -X "SELECT INBOX"
  [ "$status" -eq 0 ]
}
