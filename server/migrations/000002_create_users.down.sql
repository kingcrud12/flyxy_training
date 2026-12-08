-- 000002_create_users (down) — §4.2 du schéma BDD.
--
-- Supprime la table et, avec elle, ses contraintes, son index d'unicité et
-- ses commentaires. Annuler puis réappliquer doit repartir d'un état
-- identique : c'est ce que vérifie `make migrate-down` suivi de
-- `make migrate-up`.

DROP TABLE users;
