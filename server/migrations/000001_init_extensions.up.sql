-- 000001_init_extensions (up) — §4.1 du schéma BDD.
--
-- citext : type texte dont les comparaisons ignorent la casse. Il porte
-- l'unicité réelle de users.email : avec un text ordinaire, 'Yann@x.com' et
-- 'yann@x.com' seraient deux valeurs distinctes, donc deux comptes pour la
-- même personne, et une connexion échouerait selon la casse saisie.
-- La garantie est dans le type, pas dans un lower() que le code peut oublier.

CREATE EXTENSION IF NOT EXISTS citext;
