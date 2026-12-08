# Documentation — Flyxy Training

Ce dossier contient la documentation de conception de **Flyxy Training**, une
reprise du projet [Flyxy](../../flyxy) menée comme un exercice d'apprentissage
fullstack complet : architecture hexagonale côté serveur, PostgreSQL conteneurisé,
MVVM côté mobile, Docker et CI/CD de bout en bout.

## Sommaire

| Document | Contenu |
|---|---|
| [01 — Cahier des charges](01_cahier_des_charges.md) | Contexte, objectifs pédagogiques, périmètre fonctionnel, exigences non fonctionnelles, planning |
| [02 — Conception technique](02_conception_technique.md) | Architecture hexagonale, découpage des packages, ports & adapters, Docker, CI/CD, stratégie de tests |
| [03 — Schéma de base de données](03_schema_bdd.md) | MCD, MLD PostgreSQL, DDL, index, migrations, jeux de données |
| [04 — UI / UX](04_ui_ux.md) | Design system, parcours utilisateur, écrans, architecture MVVM côté Flutter, accessibilité |
| [05 — Feuille de route](05_feuille_de_route.md) | Epics, jalons et les 74 tickets à réaliser, avec leurs critères d'acceptation |
| [06 — Coaching blocs 3 & 4](06_coaching_blocs_3_4.md) | Couverture du référentiel RNCP 35419 par le projet, angles morts, 24 tickets ajoutés, protocole de travail |

## Convention de lecture

- Les documents sont numérotés dans l'ordre de lecture recommandé.
- Les diagrammes sont en **Mermaid** (rendus nativement par GitHub).
- Les décisions structurantes sont signalées par un encadré **Décision** et
  accompagnées de leur justification — c'est la partie la plus utile à relire
  plus tard.

## État

| Document | Statut | Dernière mise à jour |
|---|---|---|
| Cahier des charges | Rédigé | 2026-12-08 |
| Conception technique | Rédigé | 2026-12-08 |
| Schéma de base de données | Rédigé | 2026-12-08 |
| UI / UX | Rédigé | 2026-12-08 |
| Feuille de route | Rédigé | 2026-12-08 |
| Coaching blocs 3 & 4 | Rédigé | 2026-12-08 |

Aucun code n'est encore écrit : `server/` et `client_mobile/` sont vides par
construction. La documentation précède l'implémentation.

Le travail à réaliser est découpé en tickets dans la
[feuille de route](05_feuille_de_route.md), complétée par les 24 tickets du
[document de coaching](06_coaching_blocs_3_4.md) — soit 98 tickets et 454 h.

Prochain ticket à ouvrir : **FLX-170** (attributs qualité ISO 25010 et scénarios
de qualité), puis **FLX-001**. La raison de cet ordre est au §8 du document de
coaching.
