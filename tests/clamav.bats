@test "EICAR virus in body is rejected" {
  run swaks --to test@x.org --from sender@test.com \
            --server mx1-trusted.x.org --port 25 \
            --body 'X5O!P%@AP[4\PZX54(P^)7CC)7}$EICAR-STANDARD-ANTIVIRUS-TEST-FILE!$H+H*' \
            --hide-all
  [ "$status" -ne 0 ]
}

@test "EICAR virus as attachment is rejected" {
  EICAR=$(mktemp)
  printf 'X5O!P%%@AP[4\PZX54(P^)7CC)7}$EICAR-STANDARD-ANTIVIRUS-TEST-FILE!$H+H*' > "$EICAR"
  run swaks --to test@x.org --from sender@test.com \
            --server mx1-trusted.x.org --port 25 \
            --attach "@$EICAR" \
            --hide-all
  rm -f "$EICAR"
  [ "$status" -ne 0 ]
}
