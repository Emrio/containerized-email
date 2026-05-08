@test "valid login succeeds" {
  run curl -s imap://imap.x.org:143 \
       --user "test@x.org:testpassword" \
       --ssl-reqd --insecure \
       -X "SELECT INBOX"
  [ "$status" -eq 0 ]
}

@test "wrong password is rejected" {
  run curl -s imap://imap.x.org:143 \
       --user "test@x.org:wrongpassword" \
       --ssl-reqd --insecure \
       -X "SELECT INBOX"
  [ "$status" -ne 0 ]
}

@test "unknown user is rejected" {
  run curl -s imap://imap.x.org:143 \
       --user "nobody@x.org:password" \
       --ssl-reqd --insecure \
       -X "SELECT INBOX"
  [ "$status" -ne 0 ]
}
