INSERT INTO virtual_domains (name) VALUES ('x.org');

INSERT INTO virtual_users (domain_id, email, password)
  VALUES (1, 'test@x.org', '{PLAIN}testpassword');

INSERT INTO virtual_aliases (domain_id, source, destination) VALUES
  (1, 'alias@x.org',      'test@x.org'),
  (1, 'postmaster@x.org', 'test@x.org');
