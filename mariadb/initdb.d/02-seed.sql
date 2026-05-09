INSERT INTO virtual_domains (name) VALUES ('x.org');

INSERT INTO virtual_users (domain_id, email, password)
  VALUES (1, 'test@x.org', '{PLAIN}testpassword');
