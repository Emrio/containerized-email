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

@test "relay to unknown domain is rejected" {
  run swaks --to user@otherdomain.com --from sender@test.com \
            --server mx1.x.org --port 25 \
            --quit-after RCPT --hide-all
  [ "$status" -ne 0 ]
}
