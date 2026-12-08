-- 000001_init_extensions (down) — §4.1 du schéma BDD.
--
-- L'extension n'est supprimable que si aucune colonne citext ne subsiste :
-- 000002 doit donc être annulée avant celle-ci, ce que l'ordre des versions
-- de golang-migrate garantit.

DROP EXTENSION IF EXISTS citext;
