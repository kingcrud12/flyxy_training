# Flyxy Training

Reprise du projet [Flyxy](https://github.com/kingcrud12) — application mobile
d'information voyageur en Île-de-France — menée comme un **exercice
d'apprentissage fullstack** : architecture hexagonale côté serveur, PostgreSQL
conteneurisé, MVVM côté mobile, Docker et CI/CD de bout en bout.

Le périmètre fonctionnel est volontairement **figé et égal à l'existant** :
prochains départs autour de l'utilisateur à partir des données temps réel de
l'API PRIM (Île-de-France Mobilités), recherche d'arrêt, itinéraires, compte et
favoris, fil communautaire. L'exercice porte sur **la manière de construire**,
pas sur ce qui est construit.

> Ce dépôt n'est pas une évolution commerciale de Flyxy et n'est pas destiné à
> une mise en production publique.

---

## Documentation

Toute la conception est dans **[`docs/`](docs/)**. À lire dans l'ordre :

| Document | Contenu |
|---|---|
| [01 — Cahier des charges](docs/01_cahier_des_charges.md) | Contexte, objectifs pédagogiques, périmètre fonctionnel, exigences non fonctionnelles, planning |
| [02 — Conception technique](docs/02_conception_technique.md) | Architecture hexagonale, ports & adapters, Docker, CI/CD, stratégie de tests |
| [03 — Schéma de base de données](docs/03_schema_bdd.md) | MCD, MLD PostgreSQL, DDL, index, migrations |
| [04 — UI / UX](docs/04_ui_ux.md) | Design system, parcours, écrans, MVVM côté Flutter, accessibilité |
| [05 — Feuille de route](docs/05_feuille_de_route.md) | Epics, jalons et tickets avec leurs critères d'acceptation |
| [06 — Coaching blocs 3 & 4](docs/06_coaching_blocs_3_4.md) | Couverture du référentiel RNCP 35419, angles morts, protocole de travail |

Les conventions de contribution sont dans [CONTRIBUTING.md](CONTRIBUTING.md).
Les idées hors périmètre sont consignées dans [IDEAS.md](IDEAS.md).

---

## Structure du dépôt

```
flyxy_training/
├── server/           API Go, architecture hexagonale
├── client_mobile/    Application Flutter, MVVM
├── docs/             Documentation de conception
└── .github/          Workflows GitHub Actions
```

---

## Prérequis

| Outil | Version | Vérifier | Pourquoi |
|---|---|---|---|
| **Docker** + Compose v2 | Docker Desktop 4.x | `docker compose version` | PostgreSQL, API et outillage tournent en conteneurs |
| **Go** | 1.27 | `go version` | Compilation et tests du serveur |
| **Flutter** | 3.x (Dart 3.11) | `flutter doctor` | Application mobile |
| **Git** | 2.x | `git --version` | — |

Le développement se fait sur **macOS ARM64 (Apple Silicon)** : toute image
Docker utilisée doit être disponible en `linux/arm64`.

### Clés d'API

Le serveur a besoin d'une clé **API PRIM** personnelle, à obtenir gratuitement
sur [prim.iledefrance-mobilites.fr](https://prim.iledefrance-mobilites.fr).
Elle n'est jamais exposée au client mobile : le serveur joue le rôle de BFF.

Aucun secret n'est versionné. La configuration passe par variables
d'environnement, à partir du modèle `.env.example` (à venir, lot L4).

---

## Démarrage

> **Le code n'est pas encore écrit.** La documentation précède
> l'implémentation : `server/` et `client_mobile/` sont vides par construction.
> Cette section sera complétée au lot **L1** (socle d'infrastructure).

L'objectif visé, une fois le lot L1 terminé :

```bash
git clone https://github.com/kingcrud12/flyxy_training.git
cd flyxy_training
cp .env.example .env     # puis renseigner la clé PRIM
docker compose up        # PostgreSQL + migrations + API
```

---

## État d'avancement

| Lot | Contenu | État |
|---|---|---|
| L0 | Documentation de conception | Rédigée |
| L1 | Docker, PostgreSQL, migrations | À faire |
| L2 | API Go hexagonale | À faire |
| L3 | Pipeline CI/CD | À faire |
| L4 | Application mobile branchée | À faire |

Le détail ticket par ticket est dans la
[feuille de route](docs/05_feuille_de_route.md).

---

## Sources de données

Données transport fournies par **Île-de-France Mobilités** via l'API PRIM.
Leur citation est imposée par les conditions d'utilisation du service.
