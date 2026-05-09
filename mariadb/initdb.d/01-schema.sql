CREATE DATABASE IF NOT EXISTS mailserver;
USE mailserver;

CREATE TABLE virtual_domains (
  id       INT AUTO_INCREMENT PRIMARY KEY,
  name     VARCHAR(50) NOT NULL
);

CREATE TABLE virtual_users (
  id        INT AUTO_INCREMENT PRIMARY KEY,
  domain_id INT NOT NULL,
  email     VARCHAR(100) NOT NULL UNIQUE,
  password  VARCHAR(150) NOT NULL,
  FOREIGN KEY (domain_id) REFERENCES virtual_domains(id) ON DELETE CASCADE
);

CREATE TABLE virtual_aliases (
  id          INT AUTO_INCREMENT PRIMARY KEY,
  domain_id   INT NOT NULL,
  source      VARCHAR(100) NOT NULL,
  destination VARCHAR(100) NOT NULL,
  FOREIGN KEY (domain_id) REFERENCES virtual_domains(id) ON DELETE CASCADE
);

CREATE USER 'mailuser'@'%' IDENTIFIED BY 'mailpassword';
GRANT SELECT ON mailserver.* TO 'mailuser'@'%';
