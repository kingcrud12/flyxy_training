-- 000002_create_users (up) — §4.2 du schéma BDD.
--
-- Les contraintes sont déclarées en base, pas seulement validées côté Go :
-- la base est une ligne de défense. Un bug dans un repository, un script
-- d'administration ou un import manuel se heurte aux mêmes règles que l'API.

CREATE TABLE users (
    id            uuid        PRIMARY KEY,
    email         citext      NOT NULL,
    password_hash text        NOT NULL,
    first_name    text        NOT NULL,
    last_name     text        NOT NULL,
    avatar_url    text,
    created_at    timestamptz NOT NULL DEFAULT now(),
    updated_at    timestamptz NOT NULL DEFAULT now(),

    -- Unicité insensible à la casse, portée par le type citext.
    CONSTRAINT uq_users_email          UNIQUE (email),

    -- Forme minimale : du texte, un @, un point dans le domaine, aucun espace.
    -- Volontairement permissive — valider une adresse exhaustivement par
    -- expression régulière est illusoire, et seul l'envoi d'un message prouve
    -- qu'elle existe. Le but est d'arrêter les saisies manifestement fausses.
    CONSTRAINT ck_users_email_format   CHECK (email ~ '^[^@\s]+@[^@\s]+\.[^@\s]+$'),

    -- btrim avant mesure : une saisie de seuls espaces est rejetée.
    CONSTRAINT ck_users_first_name     CHECK (length(btrim(first_name)) BETWEEN 1 AND 100),
    CONSTRAINT ck_users_last_name      CHECK (length(btrim(last_name))  BETWEEN 1 AND 100),

    -- Garde-fou : un hash bcrypt fait 60 caractères. Si un mot de passe en
    -- clair arrivait là par erreur, l'insertion échouerait au lieu de réussir
    -- silencieusement.
    CONSTRAINT ck_users_password_hash  CHECK (length(password_hash) >= 50)
);

COMMENT ON TABLE  users               IS 'Comptes voyageurs';
COMMENT ON COLUMN users.password_hash IS 'Hash bcrypt, coût >= 12. Jamais exposé par l API.';
