@test "valid recipient is accepted" {
  run swaks --to test@x.org --from sender@test.com \
            --server mx1.x.org --port 25 \
            --quit-after RCPT --hide-all
  [ "$status" -eq 0 ]
}

@test "unknown recipient is rejected" {
  run swaks --to nobody@x.org --from sender@test.com \
            --server mx1.x.org --port 25 \
            --quit-after RCPT --hide-all
  [ "$status" -ne 0 ]
}

@test "alias recipient is accepted" {
  run swaks --to alias@x.org --from sender@test.com \
            --server mx1.x.org --port 25 \
            --quit-after RCPT --hide-all
  [ "$status" -eq 0 ]
}

@test "relay to unknown domain is rejected" {
  run swaks --to user@otherdomain.com --from sender@test.com \
            --server mx1.x.org --port 25 \
            --quit-after RCPT --hide-all
  [ "$status" -ne 0 ]
}

@test "authenticated submission is accepted" {
  run swaks --to external@otherdomain.com --from test@x.org \
            --server mx1.x.org --port 587 \
            --auth PLAIN --auth-user test@x.org --auth-password testpassword \
            --tls --hide-all
  [ "$status" -eq 0 ]
}

@test "unauthenticated submission is rejected" {
  run swaks --to external@otherdomain.com --from test@x.org \
            --server mx1.x.org --port 587 \
            --tls --hide-all
  [ "$status" -ne 0 ]
}

@test "submission with wrong password is rejected" {
  run swaks --to external@otherdomain.com --from test@x.org \
            --server mx1.x.org --port 587 \
            --auth PLAIN --auth-user test@x.org --auth-password wrongpassword \
            --tls --hide-all
  [ "$status" -ne 0 ]
}
