# Feuille de route et backlog — Flyxy Training

> Version 1.0 — 8 décembre 2026
> Références : [CDC](01_cahier_des_charges.md) · [Conception technique](02_conception_technique.md) · [Schéma BDD](03_schema_bdd.md) · [UI/UX](04_ui_ux.md)

---

## 1. Comment utiliser ce document

Chaque ticket est autonome : il a un objectif, une liste de tâches, et des
**critères d'acceptation vérifiables**. Un ticket n'est pas « fini » parce que
le code est écrit — il est fini quand ses critères sont vérifiés et que la
branche est fusionnée avec une CI verte.

### Règles de travail

| Règle | Détail |
|---|---|
| **Une branche par ticket** | `feature/FLX-042-filtre-departs`, `fix/FLX-061-cookie-secure` |
| **Le numéro du ticket dans chaque commit** | `feat(domain): FLX-042 filtrer les départs au-delà de 45 min` |
| **Une PR par ticket** | Même seul. La PR est l'endroit où tu relis ton propre travail à froid |
| **Jamais de poussée directe sur `main`** | Protection activée dès FLX-035 |
| **Un ticket bloqué > 2 h** | Tu le notes dans la PR, tu passes au suivant non bloquant, tu y reviens |
| **Pas de ticket hors backlog** | Une idée nouvelle va dans `IDEAS.md`. Le périmètre est figé (§4 du CDC) |

### Définition de « terminé » (DoD), valable pour tous les tickets

1. Le code compile et `make lint` ne renvoie rien.
2. Les critères d'acceptation du ticket sont tous vérifiés, à la main au moins une fois.
3. Les tests prévus par le ticket existent et passent.
4. La CI est verte sur la branche.
5. Aucun secret, aucune clé, aucun `.env` ajouté au dépôt.
6. Si le ticket change une décision de la documentation, la documentation est mise à jour **dans la même PR**.

### Échelle d'estimation

Les durées sont des **heures de travail effectif**, pour quelqu'un qui découvre
la techno visée. Si tu dépasses le double de l'estimation, c'est le signal que
le ticket était mal découpé — note-le, ça se corrige au ticket suivant.

| Taille | Durée | Signification |
|---|---|---|
| XS | ≤ 1 h | Mécanique, pas de décision à prendre |
| S | 1–3 h | Une séance |
| M | 3–6 h | Une bonne demi-journée |
| L | 6–12 h | Deux à trois séances, à découper si ça dérape |

---

## 2. Vue d'ensemble

```mermaid
flowchart LR
    E0["EPIC 0<br/>Amorçage"] --> E1["EPIC 1<br/>Infrastructure<br/>Docker + PostgreSQL"]
    E1 --> E2["EPIC 2<br/>Squelette<br/>hexagonal"]
    E2 --> E3["EPIC 3<br/>Intégration<br/>continue"]
    E3 --> E4["EPIC 4<br/>Transport<br/>+ PRIM"]
    E3 --> E5["EPIC 5<br/>Comptes<br/>+ auth"]
    E5 --> E6["EPIC 6<br/>Favoris"]
    E5 --> E7["EPIC 7<br/>Communauté"]
    E4 --> E8["EPIC 8<br/>Mobile"]
    E6 --> E8
    E7 --> E9["EPIC 9<br/>Déploiement<br/>continu"]
    E8 --> E10["EPIC 10<br/>Exploitation<br/>+ recette"]
    E9 --> E10
```

| Epic | Lot CDC | Tickets | Nombre | Charge | Objectif pédagogique dominant |
|---|---|---|---|---|---|
| **0 — Amorçage** | — | FLX-001 → 003 | 3 | 4,5 h | Hygiène de dépôt |
| **1 — Infrastructure** | L1 | FLX-010 → 018 | 9 | 30 h | **Docker, PostgreSQL, migrations** |
| **2 — Squelette hexagonal** | L2 | FLX-020 → 025 | 6 | 20 h | **Architecture hexagonale** |
| **3 — Intégration continue** | L3 | FLX-030 → 035 | 6 | 16 h | **CI** |
| **4 — Transport** | L4 | FLX-040 → 050 | 11 | 42,5 h | Domaine pur, adapters, tests |
| **5 — Comptes** | L5 | FLX-060 → 068 | 9 | 33 h | Sécurité, SQL paramétré |
| **6 — Favoris** | L6 | FLX-070 → 073 | 4 | 14,5 h | Contraintes de base, CRUD propre |
| **7 — Communauté** | L7 | FLX-080 → 085 | 6 | 27 h | Transactions, pagination curseur |
| **8 — Mobile** | L8 | FLX-090 → 100 | 11 | 66 h | **MVVM**, tests de présentation |
| **9 — Déploiement** | L9/L10 | FLX-110 → 114 | 5 | 22 h | **CD**, images immuables, rollback |
| **10 — Exploitation** | L11 | FLX-120 → 123 | 4 | 15 h | Observabilité, durcissement, recette |
| | | | **74** | **290 h** | |

À 8 h par semaine, cela représente environ **36 semaines**, soit 8 mois. À 15 h
par semaine, environ **19 semaines**, soit 5 mois. Les epics 0 à 3 (**70 h**)
constituent le socle : tant qu'ils ne sont pas finis, aucun ticket métier ne
doit commencer.

### Jalons

| Jalon | Atteint quand | Tickets |
|---|---|---|
| **J1 — Ça tourne** | `docker compose up` sur une machine vierge donne une base migrée et une API qui répond `/healthz` | FLX-001 → 025 |
| **J2 — Filet de sécurité** | Toute PR est validée automatiquement : lint, tests unitaires, tests d'intégration, scan de secrets | FLX-030 → 035 |
| **J3 — Première valeur** | L'API sert de vrais départs PRIM via l'architecture hexagonale | FLX-040 → 050 |
| **J4 — API complète** | Tous les endpoints du contrat §5.2 répondent, testés | FLX-060 → 085 |
| **J5 — Application complète** | Le mobile consomme la nouvelle API sur tous ses écrans | FLX-090 → 100 |
| **J6 — Industrialisé** | Une fusion dans `main` déploie toute seule, avec rollback | FLX-110 → 123 |

---

## 3. EPIC 0 — Amorçage du dépôt

### FLX-001 — Initialiser le dépôt et la structure monorepo
**Lot** 0 · **Dépend de** — · **Taille** S (2 h) · **Priorité** M

**Objectif.** Partir d'une base propre : un dépôt git, une arborescence figée,
rien qui traîne.

**À faire**
- `git init` à la racine de `flyxy_training`, premier commit.
- Créer `server/`, `client_mobile/`, `docs/` (déjà là), `.github/workflows/`.
- `.gitignore` racine : `.env`, `*.db`, binaires compilés, `.DS_Store`, `build/`, `.dart_tool/`, `node_modules/`.
- `README.md` racine : ce qu'est le projet, lien vers `docs/`, prérequis (Docker, Go, Flutter).
- `IDEAS.md` vide, avec une phrase expliquant son rôle.
- Dépôt distant GitHub, poussée de `main`.

**Critères d'acceptation**
- `git status` est propre après un `docker compose up` et un `flutter run`.
- Aucun fichier binaire ni `.env` dans l'historique.
- `git log` contient au moins un commit au format Conventional Commits.

**Compétence travaillée.** Hygiène de dépôt. C'est le ticket qui évite de
reproduire l'erreur de Flyxy, où la base SQLite et les `.env` sont versionnés.

---

### FLX-002 — Poser les conventions de contribution
**Lot** 0 · **Dépend de** FLX-001 · **Taille** S (1,5 h) · **Priorité** S

**À faire**
- `CONTRIBUTING.md` : conventions de branches, Conventional Commits, cycle d'une PR.
- `.github/pull_request_template.md` : numéro de ticket, ce qui change, comment ça a été vérifié, cases DoD.
- `.editorconfig` : indentation, fin de ligne, encodage.

**Critères d'acceptation**
- Ouvrir une PR affiche automatiquement le gabarit.
- Le gabarit contient une case à cocher par point de la DoD.

---

### FLX-003 — Makefile et fichiers d'environnement d'exemple
**Lot** 0 · **Dépend de** FLX-001 · **Taille** XS (1 h) · **Priorité** M

**À faire**
- `Makefile` racine avec les cibles du §8.3 de la conception, même si elles
  échouent encore : `up`, `down`, `reset`, `migrate-up`, `migrate-down`,
  `migration`, `seed`, `test`, `test-integration`, `lint`, `psql`.
- `make help` auto-documenté (commentaires `##` après chaque cible).
- `server/.env.example` listant **toutes** les variables du §7 de la conception,
  avec des valeurs de développement et un commentaire par ligne.

**Critères d'acceptation**
- `make help` liste toutes les cibles avec leur description.
- `cp server/.env.example server/.env` suffit à avoir une configuration de développement valide.
- `.env` est ignoré par git, `.env.example` est versionné.

---

## 4. EPIC 1 — Infrastructure Docker et PostgreSQL

> C'est l'epic le plus formateur du projet et celui que tu as cité en premier.
> Il ne contient volontairement **aucune ligne de logique métier** : on
> construit la machine avant de monter dedans.

### FLX-010 — Dockerfile de production de l'API
**Lot** L1 · **Dépend de** FLX-003 · **Taille** M (4 h) · **Priorité** M

**Objectif.** Une image minimale, non-root, qui contient le binaire et rien d'autre.

**À faire**
- `server/Dockerfile` multi-stage, tel que décrit au §8.1 de la conception.
- Étape de build : `golang:1.27-alpine`, `go mod download` **avant** la copie du
  code, pour que la couche de dépendances soit mise en cache.
- `CGO_ENABLED=0`, `-trimpath`, `-ldflags="-s -w"`.
- Image finale `gcr.io/distroless/static-debian12:nonroot`.
- Copier aussi `migrations/` dans l'image (elle servira au job de migration).
- `server/.dockerignore` : `.env`, `*_test.go` exclus du contexte, `.git`, binaires.

**Critères d'acceptation**
- `docker build -t flyxy-api server/` réussit sur ARM64.
- `docker image ls` montre une image **< 25 Mo**.
- `docker run --rm flyxy-api` démarre et échoue proprement sur configuration manquante, avec un message explicite (pas un panic).
- Relancer le build après avoir modifié **un fichier Go** ne retélécharge pas les dépendances (couche en cache).
- `docker run --rm --entrypoint sh flyxy-api` échoue : il n'y a pas de shell dans l'image.
- L'utilisateur du conteneur n'est pas `root` (`docker inspect` → `Config.User` = `nonroot`).

**Compétence travaillée.** Multi-stage, ordre des couches et cache, binaire
statique, surface d'attaque réduite.

---

### FLX-011 — Dockerfile de développement avec rechargement à chaud
**Lot** L1 · **Dépend de** FLX-010 · **Taille** S (2 h) · **Priorité** S

**Objectif.** Développer dans le conteneur sans reconstruire l'image à chaque
modification.

**À faire**
- `server/Dockerfile.dev` basé sur `golang:1.27-alpine`, avec `air` installé.
- `server/.air.toml` : surveiller `./`, exclure `tmp/`, relancer `go run ./cmd/api`.
- Le code source est **monté en volume**, pas copié.

**Critères d'acceptation**
- Modifier un fichier `.go` relance l'API en moins de 5 s, sans action manuelle.
- L'image de production (FLX-010) reste inchangée et n'embarque pas `air`.

---

### FLX-012 — Service PostgreSQL dans la composition
**Lot** L1 · **Dépend de** FLX-003 · **Taille** M (3 h) · **Priorité** M

**À faire**
- `docker-compose.yml` racine, service `db` sur `postgres:17-alpine`.
- Variables : `POSTGRES_USER`, `POSTGRES_PASSWORD`, `POSTGRES_DB`, lues depuis `.env`.
- `initdb` avec encodage `UTF8` et collation `fr_FR.UTF-8` (§10 du schéma BDD).
- Volume **nommé** `pgdata`, jamais un montage dans le dépôt.
- `healthcheck` : `pg_isready -U $POSTGRES_USER`, intervalle 5 s, 10 tentatives.
- Port `5432` exposé en local uniquement (`127.0.0.1:5432:5432`).
- Cibles `make psql` et `make reset`.

**Critères d'acceptation**
- `docker compose up db` démarre, et `docker compose ps` affiche `healthy` sous 15 s.
- `make psql` ouvre une session `psql` dans le conteneur.
- `SHOW server_encoding;` renvoie `UTF8`.
- `docker compose down` puis `up` **conserve** les données ; `make reset` les supprime.
- Le dossier du dépôt ne contient aucun fichier de données après démarrage.

**Compétence travaillée.** Volumes nommés, healthcheck, cycle de vie des données
en conteneur.

---

### FLX-013 — Service de migration et deux premières migrations
**Lot** L1 · **Dépend de** FLX-012 · **Taille** M (4 h) · **Priorité** M

**À faire**
- Service `migrate` dans la composition, image `migrate/migrate`, montage de
  `server/migrations`, `depends_on: db` avec `condition: service_healthy`.
- `server/migrations/000001_init_extensions.{up,down}.sql` (§4.1 du schéma BDD).
- `server/migrations/000002_create_users.{up,down}.sql` (§4.2).
- Cibles `make migrate-up`, `make migrate-down`, `make migration name=…`.

**Critères d'acceptation**
- `make migrate-up` sur une base vierge crée la table `users` avec **toutes** ses contraintes.
- `\d users` dans `psql` montre `uq_users_email`, `ck_users_email_format`, `ck_users_first_name`, `ck_users_last_name`, `ck_users_password_hash`.
- `INSERT` d'un email invalide est **rejeté** par la base.
- `INSERT` de deux utilisateurs avec `Yann@x.com` et `yann@x.com` est rejeté (test de `citext`).
- `make migrate-down` puis `make migrate-up` fonctionne sans erreur.
- La table `schema_migrations` reflète la version courante.

**Compétence travaillée.** Migrations versionnées, contraintes déclaratives,
`citext`. C'est ici qu'on apprend que la base est une ligne de défense, pas un
simple entrepôt.

---

### FLX-014 — Migrations restantes : favoris, social, déclencheur
**Lot** L1 · **Dépend de** FLX-013 · **Taille** M (4 h) · **Priorité** M

**À faire**
- `000003_create_favorites` (§4.3 du schéma BDD).
- `000004_create_social` (§4.4), index partiels compris.
- `000005_updated_at_trigger` (§4.5).

**Critères d'acceptation**
- `make migrate-up` depuis une base vierge applique les 5 migrations sans erreur.
- Un `UPDATE` sur `users` modifie `updated_at` **sans** que la requête ne le mentionne.
- Insérer deux fois le même `(user_id, stop_area_id)` dans `favorite_places` échoue avec le code `23505`.
- Insérer un `post` avec `body` vide et `image_url` nul échoue (`ck_posts_not_empty`).
- `DELETE FROM users WHERE id = …` supprime en cascade favoris, publications, commentaires et likes — vérifié par comptage avant/après.
- `EXPLAIN` d'une requête de fil (§7 du schéma BDD) utilise `idx_posts_feed`.
- Enchaîner `up` → `down` → `up` repart d'une base identique.

---

### FLX-015 — Jeu de données de développement
**Lot** L1 · **Dépend de** FLX-014 · **Taille** S (2,5 h) · **Priorité** S

**À faire**
- `server/migrations/seed/dev_seed.sql` conforme au §9 du schéma BDD.
- Identifiants UUID **fixes**, écrits en dur, pour que les tests manuels soient reproductibles.
- Recalcul des compteurs en fin de script.
- Cible `make seed`, refusant de s'exécuter si `APP_ENV=production`.

**Critères d'acceptation**
- `make seed` sur une base migrée insère 3 utilisateurs, 6 favoris, 10 publications, 15 commentaires, ~20 likes.
- La requête de contrôle de cohérence (§7 du schéma BDD) renvoie **zéro ligne**.
- Rejouer `make seed` deux fois de suite ne duplique rien (script idempotent, `ON CONFLICT DO NOTHING`).
- `make seed` avec `APP_ENV=production` s'arrête avec un message d'erreur.

---

### FLX-016 — Image Docker Flutter pour la CI
**Lot** L1 · **Dépend de** FLX-003 · **Taille** M (5 h) · **Priorité** S

> **Point d'attention — lis-le avant de commencer.**
> Un build **iOS ne peut pas être conteneurisé** : Xcode n'existe que sur macOS
> et il n'y a pas de conteneur macOS. Cette image couvre donc : `dart analyze`,
> `flutter test`, build **APK Android**, et éventuellement Flutter web. Le
> développement quotidien et les builds iOS restent en natif sur ton M1. Vouloir
> tout mettre dans Docker ici serait une impasse, et le savoir fait partie de
> l'apprentissage.

**À faire**
- `client_mobile/Dockerfile.ci` : base `ubuntu:24.04` ou image Flutter communautaire, SDK Flutter épinglé à la version du projet, SDK Android en ligne de commande, licences acceptées.
- Préchauffer le cache `pub` : copier `pubspec.yaml`/`pubspec.lock` et lancer `flutter pub get` **avant** de copier le code.
- Point d'entrée paramétrable : `analyze`, `test`, `build-apk`.
- Service `flutter` dans `docker-compose.ci.yml`, non démarré par défaut (profil `mobile`).

**Critères d'acceptation**
- `docker build -f client_mobile/Dockerfile.ci` réussit sur ARM64 et sur AMD64.
- `docker compose run --rm flutter analyze` ne renvoie aucun avertissement.
- `docker compose run --rm flutter test` exécute les tests et sort en code 0.
- `docker compose run --rm flutter build-apk` produit un `.apk` dans un volume monté.
- Modifier un fichier `.dart` sans toucher `pubspec.yaml` ne relance pas `pub get` (cache efficace).
- Le `README` de `client_mobile/` précise explicitement que l'image ne construit pas iOS, et pourquoi.

**Compétence travaillée.** Conteneuriser une chaîne de build lourde, et
reconnaître les limites de Docker — ce dernier point est le vrai enseignement
du ticket.

---

### FLX-017 — Composition complète et outillage
**Lot** L1 · **Dépend de** FLX-011, FLX-013, FLX-016 · **Taille** M (3,5 h) · **Priorité** M

**À faire**
- Assembler `docker-compose.yml` : `db`, `migrate`, `api`, `adminer`.
- `api` dépend de `migrate` avec `condition: service_completed_successfully`.
- `adminer` dans un profil `tools`, sur `localhost:8081`.
- `docker-compose.override.yml` pour le développement : `api` construit depuis `Dockerfile.dev`, code monté en volume.
- Cibles `make up`, `make down`, `make logs`.

**Critères d'acceptation**
- `make up` démarre la pile dans le bon ordre : `db` sain → `migrate` terminé → `api` démarré.
- L'API n'essaie jamais de se connecter à une base non migrée.
- `docker compose --profile tools up adminer` donne accès à la base via le navigateur.
- `make down` arrête tout sans supprimer `pgdata`.
- `make logs` suit les journaux de tous les services.

---

### FLX-018 — Valider le démarrage sur machine vierge
**Lot** L1 · **Dépend de** FLX-015, FLX-017 · **Taille** S (2 h) · **Priorité** M

**Objectif.** Vérifier ENF-09, le critère d'acceptation global n° 1 du CDC.

**À faire**
- Rédiger la section « Démarrage » du `README` racine : prérequis, 4 commandes maximum.
- Tester la procédure dans un clone **neuf**, dans un dossier différent, avec `docker system prune -a` au préalable.
- Noter chaque étape manquante et la corriger, jusqu'à ce que la procédure tienne.

**Critères d'acceptation**
- Sur un clone neuf : `cp server/.env.example server/.env && make up && make seed` donne une API fonctionnelle, sans aucune autre étape.
- Le temps total, build compris, est mesuré et noté dans le `README`.
- Un tiers suivant le `README` sans poser de question arrive au même résultat.

---

## 5. EPIC 2 — Squelette hexagonal

### FLX-020 — Module Go, arborescence et configuration validée
**Lot** L2 · **Dépend de** FLX-010 · **Taille** M (4 h) · **Priorité** M

**À faire**
- `go mod init`, arborescence `internal/` complète du §2 de la conception (dossiers vides avec un `doc.go` expliquant le rôle de chacun).
- `internal/config/config.go` : lecture de **toutes** les variables du §7, avec valeurs par défaut.
- Validation au démarrage : `DATABASE_URL` présente, `JWT_SECRET` ≥ 32 octets, `PRIM_API_KEY` présente si `PRIM_MODE=live`.
- En cas d'erreur : message listant **toutes** les variables manquantes d'un coup, puis sortie en code 1.

**Critères d'acceptation**
- Démarrer sans `JWT_SECRET` affiche « JWT_SECRET manquant » et sort en code 1, sans panic ni trace de pile.
- Démarrer avec un `JWT_SECRET` de 10 caractères est refusé avec un message explicite.
- Démarrer avec deux variables manquantes les signale **toutes les deux** en une fois.
- `config.Load()` est couvert par des tests en table.
- Aucune variable d'environnement n'est lue ailleurs que dans `internal/config`.

---

### FLX-021 — Journalisation structurée et identifiant de corrélation
**Lot** L2 · **Dépend de** FLX-020 · **Taille** S (3 h) · **Priorité** M

**À faire**
- `internal/platform/logging` : `log/slog` en JSON, niveau piloté par `LOG_LEVEL`.
- Middleware `RequestID` : génère un ULID, le place dans le `context`, le renvoie en en-tête `X-Request-Id`.
- Middleware de journalisation HTTP : une ligne par requête avec `request_id`, `method`, `path`, `status`, `duration_ms`.
- Fonction d'extraction du logger depuis le `context`.

**Critères d'acceptation**
- Chaque requête produit exactement **une** ligne JSON de journal.
- La réponse HTTP porte un en-tête `X-Request-Id`, et cette valeur apparaît dans la ligne de journal.
- `LOG_LEVEL=warn` supprime les lignes `info` sans rien casser.
- Aucune valeur sensible dans les journaux : test sur `POST /auth/login`, le corps n'apparaît pas.

---

### FLX-022 — Serveur HTTP, routeur, arrêt propre et /healthz
**Lot** L2 · **Dépend de** FLX-021 · **Taille** M (4 h) · **Priorité** M

**À faire**
- `cmd/api/main.go` : composition root, et **rien d'autre** — aucune logique.
- `adapter/in/rest/router.go` : routeur Gin, groupe `/api/v1`, chaîne de middlewares du §5.1 de la conception.
- `GET /healthz` renvoyant `{"status":"ok"}`.
- Timeouts `ReadTimeout`/`WriteTimeout` depuis la configuration.
- Arrêt propre : `SIGTERM` → arrêt du serveur avec un délai de grâce de 10 s, fermeture des ressources.

**Critères d'acceptation**
- `curl localhost:8080/healthz` renvoie 200.
- `docker compose stop api` laisse une requête en cours se terminer, puis s'arrête — visible dans les journaux.
- Le conteneur s'arrête en moins de 11 s, sans `SIGKILL`.
- `main.go` fait moins de 100 lignes et ne contient aucun `if` métier.

---

### FLX-023 — Pool de connexions pgx et /readyz
**Lot** L2 · **Dépend de** FLX-022, FLX-013 · **Taille** M (3,5 h) · **Priorité** M

**À faire**
- `adapter/out/postgres/pool.go` : `pgxpool`, paramètres du §5.3 de la conception, lus depuis la configuration.
- `GET /readyz` : `SELECT 1` avec un timeout de 2 s → 200 si la base répond, 503 sinon.
- Fermeture du pool à l'arrêt.

**Critères d'acceptation**
- `/readyz` renvoie 200 quand la base tourne.
- `docker compose stop db` → `/readyz` renvoie 503 sous 3 s, avec un corps d'erreur au format standard.
- `docker compose start db` → `/readyz` repasse à 200 sans redémarrer l'API.
- `/healthz` reste à 200 pendant toute la coupure (distinction vivacité / disponibilité respectée).

---

### FLX-024 — Erreurs du domaine et format de réponse uniforme
**Lot** L2 · **Dépend de** FLX-022 · **Taille** S (3 h) · **Priorité** M

**À faire**
- `internal/domain/errors.go` : erreurs sentinelles du §5.1 de la conception.
- `adapter/in/rest/errors.go` : table de traduction erreur → code HTTP + code applicatif.
- Format d'erreur unique `{"error":{"code","message","request_id"}}`.
- Middleware `Recovery` : une panique devient un 500 au même format, avec la pile journalisée côté serveur uniquement.

**Critères d'acceptation**
- Un test en table couvre **chaque** ligne de la table de traduction.
- Une route de test qui panique renvoie un 500 propre, et l'API ne s'arrête pas.
- Aucune réponse d'erreur ne laisse fuir un message interne (nom de table, requête SQL, chemin de fichier).
- Le `request_id` de la réponse d'erreur correspond à celui de l'en-tête.

---

### FLX-025 — Test d'architecture
**Lot** L2 · **Dépend de** FLX-020 · **Taille** S (2,5 h) · **Priorité** M

**Objectif.** Rendre ENF-12 automatique. Sans ce test, la règle sera violée dans
les trois mois.

**À faire**
- `test/architecture_test.go`, utilisant `go/parser` ou `golang.org/x/tools/go/packages`.
- Règle 1 : aucun fichier de `internal/domain/...` n'importe un paquet hors bibliothèque standard.
- Règle 2 : aucun fichier de `internal/application/...` n'importe `internal/adapter/...`.
- Règle 3 : aucun fichier de `internal/domain/...` n'importe `internal/application/...` ni `internal/adapter/...`.

**Critères d'acceptation**
- Le test passe sur le code actuel.
- Ajouter volontairement `import "github.com/gin-gonic/gin"` dans un fichier du domaine fait **échouer** le test, avec un message nommant le fichier et l'import fautif.
- Le test tourne en moins de 5 s.

---

## 6. EPIC 3 — Intégration continue

### FLX-030 — Workflow CI : format et analyse statique
**Lot** L3 · **Dépend de** FLX-025 · **Taille** S (3 h) · **Priorité** M

**À faire**
- `.github/workflows/ci.yml`, déclenché sur `push` et `pull_request`.
- Job `quality` : `actions/setup-go` avec cache, `gofmt -l .` (sortie non vide = échec), `go vet ./...`, `golangci-lint run`.
- `server/.golangci.yml` : linters `errcheck`, `govet`, `staticcheck`, `revive`, `gosec`, `ineffassign`, `misspell`.

**Critères d'acceptation**
- Un push avec un fichier mal formaté fait échouer la CI, et le journal nomme le fichier.
- `make lint` en local donne exactement le même résultat que la CI.
- Le job dure moins de 3 minutes grâce au cache.

---

### FLX-031 — Tests unitaires et seuil de couverture
**Lot** L3 · **Dépend de** FLX-030 · **Taille** S (3 h) · **Priorité** M

**À faire**
- Job `unit` : `go test ./internal/domain/... ./internal/application/... -race -coverprofile=cover.out`.
- Calcul de la couverture globale de ces deux arbres, échec sous **70 %** (ENF-10).
- Publication du rapport en artefact de build.

**Critères d'acceptation**
- Le job échoue si la couverture passe sous 70 %, avec le pourcentage dans le message.
- `-race` est actif : une donnée partagée non protégée fait échouer le job.
- Le rapport de couverture est téléchargeable depuis l'interface GitHub.

---

### FLX-032 — Tests d'intégration sur PostgreSQL éphémère
**Lot** L3 · **Dépend de** FLX-031 · **Taille** M (4 h) · **Priorité** M

**À faire**
- Job `integration` avec `services: postgres:17` et un healthcheck.
- Application des migrations avant les tests.
- Étape de réversibilité : `up` → `down` → `up` sur une base vierge (règle 5 du §8 du schéma BDD).
- `go test ./test/integration/... -tags=integration`.
- Les tests d'intégration portent une étiquette de build, pour qu'ils ne tournent pas avec `make test`.

**Critères d'acceptation**
- Le job passe à vide (aucun test d'intégration encore écrit) sans échouer.
- Casser volontairement un fichier `.down.sql` fait échouer l'étape de réversibilité.
- `make test` en local n'exécute **pas** les tests d'intégration ; `make test-integration` oui.

---

### FLX-033 — Scan de secrets et build d'image
**Lot** L3 · **Dépend de** FLX-030 · **Taille** S (2 h) · **Priorité** M

**À faire**
- Job `secrets` : `gitleaks`, sur le diff et sur l'historique.
- Job `build` : `docker build` de l'image de production, **sans publication**.

**Critères d'acceptation**
- Ajouter une fausse clé au format PRIM dans un fichier fait échouer la CI.
- Le job `build` échoue si le `Dockerfile` est cassé.
- Les deux jobs tournent en parallèle des tests, pas en série.

---

### FLX-034 — Job mobile dans la CI
**Lot** L3 · **Dépend de** FLX-016, FLX-030 · **Taille** S (3 h) · **Priorité** S

**À faire**
- Job `mobile`, déclenché uniquement si `client_mobile/**` a changé (filtre de chemin).
- `dart format --set-exit-if-changed`, `dart analyze`, `flutter test`.
- Réutiliser l'image de FLX-016 ou `subosito/flutter-action`, avec cache `pub`.

**Critères d'acceptation**
- Une PR ne touchant que `server/` ne déclenche pas le job mobile.
- Un avertissement d'analyse Dart fait échouer la CI.
- Le job dure moins de 6 minutes.

---

### FLX-035 — Protection de la branche principale
**Lot** L3 · **Dépend de** FLX-031, FLX-032, FLX-033 · **Taille** XS (1 h) · **Priorité** M

**À faire**
- Règle de protection sur `main` : poussée directe interdite, PR obligatoire,
  jobs `quality`, `unit`, `integration`, `secrets`, `build` requis, branche à
  jour avant fusion, historique linéaire.

**Critères d'acceptation**
- `git push origin main` depuis le local est **refusé** par GitHub.
- Une PR avec une CI rouge ne propose pas le bouton de fusion.
- La fusion produit un historique linéaire (squash ou rebase).

> 🏁 **Jalon J2 atteint.** À partir d'ici, tout le travail métier est protégé par un filet.

---

## 7. EPIC 4 — Domaine transport et adapter PRIM

### FLX-040 — Domaine : Location
**Lot** L4 · **Dépend de** FLX-025 · **Taille** S (2,5 h) · **Priorité** M

**À faire**
- `internal/domain/transport/location.go` : constructeur validant, `DistanceTo` (haversine).
- Reprendre `flyxy_refonte_api/internal/domain/location.go`, qui est déjà correct, et le compléter.

**Critères d'acceptation**
- Tests en table : latitude −91, 91, NaN, longitude −181, 181, NaN → toutes rejetées avec `ErrInvalidLocation`.
- Les bornes exactes (−90, 90, −180, 180) sont **acceptées**.
- `DistanceTo` entre deux points connus (Châtelet ↔ Gare du Nord) donne la bonne distance à ±1 %.
- `DistanceTo` d'un point à lui-même vaut 0.
- Aucun import hors stdlib (vérifié par FLX-025).

---

### FLX-041 — Domaine : Departure, Station et énumérations
**Lot** L4 · **Dépend de** FLX-040 · **Taille** M (3,5 h) · **Priorité** M

**À faire**
- `departure.go`, `station.go`, `transport_mode.go`, `departure_status.go`, selon le diagramme §3.1 de la conception.
- `WaitingTime(now)`, `Delay()`, `IsUsable()`.
- `Station.SortByDistance(origin)`.

**Critères d'acceptation**
- `WaitingTime` avec une heure passée renvoie 0, jamais un négatif.
- `WaitingTime` arrondit correctement : 4 min 30 s → 5, 4 min 29 s → 4.
- `Delay` d'un départ en avance renvoie 0.
- `IsUsable` est faux si `ExpectedTime` est la valeur zéro.
- Le tri par distance est **stable** : deux arrêts équidistants gardent leur ordre d'origine.
- L'horloge est injectée dans tous les tests, jamais `time.Now()`.

---

### FLX-042 — Domaine : filtrage des départs
**Lot** L4 · **Dépend de** FLX-041 · **Taille** S (3 h) · **Priorité** M

**À faire**
- `filter.go` : `UpcomingDepartures(departures, now, horizonMinutes, maxPerStation)`.
- Écarter les départs inexploitables, ceux au-delà de l'horizon, trier par heure, tronquer.

**Critères d'acceptation**
- Un départ à 46 min est écarté, un départ à 44 min est gardé (horizon 45).
- Un départ sans heure réelle est écarté.
- La sortie est triée par heure croissante, tri stable.
- `maxPerStation = 0` signifie « pas de limite ».
- Une entrée vide renvoie une tranche vide, **non nulle** (pas de `nil` qui sérialiserait en `null`).
- La fonction ne modifie pas la tranche d'entrée.

---

### FLX-043 — Ports du contexte transport
**Lot** L4 · **Dépend de** FLX-042 · **Taille** S (2 h) · **Priorité** M

**À faire**
- `ports/out/station_provider.go` et `ports/in/transport.go`, selon le §4 de la conception.
- Un doublure en mémoire dans `adapter/out/memory/station_provider.go`, pilotable par les tests.

**Critères d'acceptation**
- Les interfaces ne mentionnent **aucun** type d'infrastructure : ni `http`, ni `pgx`, ni JSON.
- Chaque méthode prend un `context.Context` en premier argument.
- La doublure en mémoire permet de simuler : succès, liste vide, erreur upstream, lenteur.

---

### FLX-044 — Cas d'usage : départs à proximité
**Lot** L4 · **Dépend de** FLX-043 · **Taille** M (4 h) · **Priorité** M

**À faire**
- `application/service/get_stations.go`, conforme au flux §6.1 de la conception.
- Rayon par défaut 500 m, maximum 2 000 m, horloge injectée.

**Critères d'acceptation**
- Rayon 0 → 500 m est utilisé (vérifié sur la doublure).
- Rayon 2 001 → `ErrInvalidRadius`, sans appel au fournisseur.
- Rayon négatif → `ErrInvalidRadius`.
- Aucun arrêt renvoyé → `ErrStationNotFound`.
- Des arrêts mais aucun départ exploitable → `ErrDepartureNotFound`.
- 8 arrêts en entrée → 5 au maximum en sortie, les plus proches.
- Le test s'exécute **sans base, sans réseau, sans serveur HTTP**, en moins de 50 ms.

---

### FLX-045 — Adapter Navitia : modèle et parsing
**Lot** L4 · **Dépend de** FLX-041 · **Taille** M (5 h) · **Priorité** M

**À faire**
- Reprendre `flyxy_refonte_api/internal/adapter/out/navitia/` (modèle + parser), le compléter.
- Enregistrer dans `test/fixtures/` des réponses **réelles** de PRIM : `places_nearby`, `departures` (avec un retard, une suppression, un horaire théorique), une réponse d'erreur, un JSON malformé.
- Anonymiser les fixtures : aucune clé d'API, aucune coordonnée personnelle.

**Critères d'acceptation**
- Le parsing d'une réponse réelle produit les bonnes entités : mode, code de ligne, couleur normalisée sans `#` et en majuscules, direction, quai.
- Les statuts `deleted`, `delayed`, `added`, `unchanged` sont traduits correctement, et `base_schedule` donne `no_data`.
- Un mode commercial inconnu donne `unknown`, sans erreur.
- Une réponse portant un champ `error` donne `ErrInvalidPayload`.
- Les horaires sont interprétés en `Europe/Paris`, y compris autour d'un changement d'heure (test dédié).
- Aucune fixture ne contient de secret (vérifié par le scan de FLX-033).

---

### FLX-046 — Adapter PRIM : client HTTP
**Lot** L4 · **Dépend de** FLX-045 · **Taille** M (4 h) · **Priorité** M

**À faire**
- Reprendre `flyxy_refonte_api/internal/adapter/out/prim/api.go`.
- Timeout 10 s, propagation du `context`, en-tête `apikey`.
- Traduction des statuts HTTP vers les erreurs du domaine (§5.4 de la conception).
- Tests contre un `httptest.Server` servant les fixtures.

**Critères d'acceptation**
- 401 et 403 → `ErrUpstreamUnauthorized` ; 404 → `ErrStationNotFound` ; 429 → `ErrRateLimited` ; 500 → `ErrUpstreamUnavailable` ; JSON cassé → `ErrInvalidPayload`.
- Un serveur qui ne répond pas en 10 s donne `ErrUpstreamUnavailable`, et la requête est bien annulée (vérifié côté serveur de test).
- Annuler le `context` de l'appelant interrompt la requête en vol.
- La clé d'API n'apparaît **jamais** dans un journal ni dans un message d'erreur (test explicite).

---

### FLX-047 — Concurrence bornée et cache du référentiel
**Lot** L4 · **Dépend de** FLX-046 · **Taille** M (4 h) · **Priorité** S

**Objectif.** Corriger le défaut identifié dans l'existant : les départs de
chaque arrêt sont récupérés en série (§5.4 de la conception).

**À faire**
- Remplacer la boucle séquentielle par `errgroup` avec `SetLimit(4)`.
- Réassembler les résultats dans l'ordre d'origine (ne pas dépendre de l'ordre d'arrivée).
- Un arrêt en erreur est ignoré, mais compté et journalisé.
- Cache mémoire de `places_nearby` : 10 minutes, clé = coordonnées arrondies à ~50 m, éviction simple.

**Critères d'acceptation**
- Avec 8 arrêts simulés répondant en 300 ms chacun, l'appel complet prend **moins de 1 s** (contre ~2,4 s avant). Mesure consignée dans la PR.
- L'ordre des arrêts en sortie est identique à l'ordre de `places_nearby`.
- Un arrêt renvoyant 500 n'empêche pas les 7 autres de remonter.
- Deux appels successifs aux mêmes coordonnées ne déclenchent qu'un seul appel `places_nearby`.
- Le cache ne stocke **aucun horaire** — vérifié par test.
- `-race` ne signale rien.

---

### FLX-048 — Adapter de fixtures (mode hors ligne)
**Lot** L4 · **Dépend de** FLX-045 · **Taille** S (2,5 h) · **Priorité** S

**À faire**
- `adapter/out/prim/fixtures` implémentant `StationProvider` à partir de `test/fixtures/`.
- Sélection par `PRIM_MODE` dans la composition root.
- Les horaires des fixtures sont **recalés sur l'heure courante** au chargement, sinon tous les départs sont périmés.

**Critères d'acceptation**
- `PRIM_MODE=fixtures make up` donne une API qui sert des départs sans aucun accès réseau (vérifié en coupant le réseau).
- Les départs servis sont toujours dans les 45 minutes à venir, quelle que soit l'heure du test.
- `PRIM_MODE=live` sans `PRIM_API_KEY` refuse de démarrer (déjà couvert par FLX-020).

---

### FLX-049 — Endpoint : départs à proximité
**Lot** L4 · **Dépend de** FLX-044, FLX-046, FLX-024 · **Taille** M (4 h) · **Priorité** M

**À faire**
- Handler `GET /api/v1/stations/nearby`, DTO et mapping conformes au §5.2 de la conception.
- Validation des paramètres `lat`, `lon`, `radius`.
- Champ `distance_meters` calculé, `meta.generated_at`, `meta.source`.

**Critères d'acceptation**
- La réponse est **exactement** celle du §5.2 (comparaison JSON dans un test).
- `lat` absente → 400 au format d'erreur standard.
- `lat=abc` → 400. `radius=5000` → 400.
- Aucun arrêt → 404 avec `code: "not_found"`.
- PRIM indisponible → 503 avec `code: "upstream_unavailable"`.
- Le handler fait moins de 40 lignes et n'appelle qu'un seul port d'entrée.
- Un test HTTP bout en bout avec `PRIM_MODE=fixtures` valide le parcours complet.

> 🏁 **Jalon J3 atteint** une fois ce ticket fusionné.

---

### FLX-050 — Endpoints transport restants
**Lot** L4 · **Dépend de** FLX-049 · **Taille** L (8 h) · **Priorité** S

**À faire**
- `GET /stations/{id}/departures`, `GET /places?q=`, `GET /journeys`, `GET /vehicle-journeys/{id}`, `GET /disruptions`.
- Pour chacun : extension de `StationProvider`, cas d'usage, handler, DTO, fixtures, tests.

**Critères d'acceptation**
- Les 5 endpoints répondent conformément au contrat §5.2.
- `q` de moins de 2 caractères → 400 sans appel à PRIM.
- `from` et `to` identiques sur `/journeys` → 400.
- Chaque endpoint a au moins un test de succès et un test d'erreur.
- Aucun handler ne contient de règle métier.

---

## 8. EPIC 5 — Comptes et authentification

### FLX-060 — Domaine : Email, Password, User
**Lot** L5 · **Dépend de** FLX-025 · **Taille** M (3,5 h) · **Priorité** M

**À faire**
- `domain/account/email.go` : type dédié, normalisation en minuscules, validation.
- `password.go` : validation de robustesse (≥ 8 caractères). **Pas de hachage ici.**
- `user.go` : constructeur garantissant les invariants, `PasswordHash` opaque.
- `String()` sur `User` masquant le hash.

**Critères d'acceptation**
- `NewEmail(" Yann@Mail.COM ")` donne `yann@mail.com`.
- Emails invalides rejetés : sans `@`, sans domaine, avec espace interne, vide.
- Mot de passe de 7 caractères rejeté, de 8 accepté.
- `fmt.Sprintf("%v", user)` ne contient jamais le hash — test explicite.
- Aucun import hors stdlib.

---

### FLX-061 — Ports du contexte account
**Lot** L5 · **Dépend de** FLX-060 · **Taille** S (2 h) · **Priorité** M

**À faire**
- `ports/out/user_repository.go`, `password_hasher.go`, `token_issuer.go`.
- Doublures en mémoire pour chacun.

**Critères d'acceptation**
- `PasswordHasher` ne mentionne pas bcrypt dans sa signature.
- `TokenIssuer` ne mentionne pas JWT.
- Les doublures permettent de simuler : utilisateur inexistant, email déjà pris, erreur de base.

---

### FLX-062 — Adapters de sécurité : bcrypt et JWT
**Lot** L5 · **Dépend de** FLX-061 · **Taille** M (3,5 h) · **Priorité** M

**À faire**
- `adapter/out/security/bcrypt.go` : coût depuis la configuration, 12 par défaut.
- `adapter/out/security/jwt.go` : HS256, claims `sub`, `iat`, `exp`, TTL configurable.

**Critères d'acceptation**
- Deux hachages du même mot de passe donnent deux résultats différents (sel), et `Verify` accepte les deux.
- `Verify` avec un mauvais mot de passe renvoie faux, sans erreur.
- Un jeton expiré est rejeté par `Parse`.
- Un jeton signé avec un autre secret est rejeté.
- Un jeton dont l'algorithme a été changé en `none` est **rejeté** (test de l'attaque classique).
- Le coût 12 est effectivement appliqué (lisible dans le préfixe du hash).

---

### FLX-063 — Repository PostgreSQL : utilisateurs
**Lot** L5 · **Dépend de** FLX-061, FLX-023 · **Taille** M (5 h) · **Priorité** M

**À faire**
- `adapter/out/postgres/user_repository.go` : `Create`, `ByID`, `ByEmail`, `Update`, `Delete`.
- SQL en constantes nommées, toujours paramétré.
- Traduction des erreurs PostgreSQL (§5.3 de la conception).
- Tests d'intégration, étiquetés `integration`, avec nettoyage entre chaque test.

**Critères d'acceptation**
- Créer deux utilisateurs avec le même email donne `ErrAlreadyExists`, pas une erreur brute `pgconn`.
- `ByEmail("YANN@X.COM")` retrouve l'utilisateur créé avec `yann@x.com`.
- `ByID` sur un identifiant inconnu donne `ErrNotFound`, pas `nil, nil`.
- `Delete` supprime en cascade : un test crée un utilisateur avec favoris et publications, le supprime, et vérifie que tout a disparu.
- Aucune requête n'est construite par concaténation (revue + `gosec`).
- Les tests tournent sur la base de la CI et en local, sans adaptation.

---

### FLX-064 — Cas d'usage : inscription
**Lot** L5 · **Dépend de** FLX-062, FLX-063 · **Taille** S (3 h) · **Priorité** M

**À faire**
- `application/service/register_user.go`, conforme au flux §6.2 de la conception.
- Handler `POST /api/v1/auth/register`, DTO d'entrée validé.

**Critères d'acceptation**
- Inscription valide → 201 avec `id`, `email`, `first_name`, `last_name`. **Jamais** le hash.
- Email déjà pris → 409 `conflict`.
- Mot de passe trop court → 400, et **aucune** écriture en base.
- Email invalide → 400.
- Le mot de passe en clair n'apparaît dans aucun journal (test sur la sortie du logger).
- Test unitaire du service avec doublures, plus un test HTTP bout en bout avec la vraie base.

---

### FLX-065 — Cas d'usage : connexion et cookie de session
**Lot** L5 · **Dépend de** FLX-064 · **Taille** M (4 h) · **Priorité** M

**À faire**
- `authenticate_user.go` : vérification du mot de passe, émission du jeton.
- `POST /auth/login` : pose le cookie `HttpOnly`, `SameSite=Lax`, `Secure` hors développement, `Max-Age` = TTL.
- `POST /auth/logout` : efface le cookie.

**Critères d'acceptation**
- Connexion valide → 200, en-tête `Set-Cookie` présent avec tous les attributs attendus.
- Mauvais mot de passe **et** email inconnu renvoient le **même** message et le même code 401 — aucune énumération de comptes possible.
- Le temps de réponse est comparable dans les deux cas (la vérification bcrypt est faite même si l'utilisateur n'existe pas).
- `APP_ENV=production` → le cookie porte `Secure` ; en développement local, non.
- `logout` renvoie un cookie expiré, et l'ancien jeton ne donne plus accès.

---

### FLX-066 — Middleware d'authentification
**Lot** L5 · **Dépend de** FLX-065 · **Taille** S (3 h) · **Priorité** M

**À faire**
- `AuthRequired` : lit le cookie, valide le jeton, place l'identifiant dans le `context`.
- `AuthOptional` : même chose, mais n'échoue pas en l'absence de jeton.
- Groupes de routes protégés dans le routeur.

**Critères d'acceptation**
- Requête sans cookie sur une route protégée → 401 `unauthenticated`.
- Jeton expiré → 401. Jeton falsifié → 401.
- Le handler protégé récupère le bon identifiant d'utilisateur depuis le `context`.
- Sur une route en auth optionnelle, l'absence de cookie donne 200 avec un contexte anonyme.
- Le middleware ne touche pas la base : il ne fait que valider le jeton.

---

### FLX-067 — Profil : lecture, modification, suppression
**Lot** L5 · **Dépend de** FLX-066 · **Taille** M (4 h) · **Priorité** M

**À faire**
- `GET /me`, `PATCH /me` (prénom, nom), `DELETE /me`.
- `DELETE /me` exige le mot de passe courant dans le corps de la requête.

**Critères d'acceptation**
- `GET /me` renvoie le profil sans hash ni données d'un autre utilisateur.
- `PATCH /me` avec un prénom vide → 400.
- `DELETE /me` sans mot de passe → 400 ; avec un mauvais mot de passe → 401.
- `DELETE /me` réussi → 204, le cookie est effacé, et un `GET /me` suivant donne 401.
- Après suppression, aucune ligne liée ne subsiste (EF-23) — vérifié par comptage dans un test d'intégration.

---

### FLX-068 — Port MediaStore et envoi d'avatar
**Lot** L5 · **Dépend de** FLX-067 · **Taille** M (5 h) · **Priorité** C

**À faire**
- `ports/out/media_store.go`, implémentation `local` écrivant dans un volume Docker.
- `POST /me/avatar` en `multipart/form-data`.
- Validation : type MIME réel (lecture des octets d'en-tête, **pas** l'extension), taille ≤ 5 Mo, formats JPEG/PNG/WebP.
- Service de fichiers statiques sur `/media/*`.

**Critères d'acceptation**
- Un fichier `.png` valide est accepté, et `avatar_url` est mis à jour.
- Un fichier `.exe` renommé en `.png` est **rejeté** (détection par contenu).
- Un fichier de 6 Mo est rejeté avec 413.
- Le nom du fichier stocké est généré, jamais celui fourni par le client (pas de traversée de chemin).
- L'avatar précédent est supprimé lors d'un remplacement.

---

## 9. EPIC 6 — Favoris

### FLX-070 — Domaine et ports des favoris
**Lot** L6 · **Dépend de** FLX-060 · **Taille** S (2,5 h) · **Priorité** M

**Critères d'acceptation**
- `FavoritePlace` refuse un libellé vide ou de plus de 60 caractères, et un `stop_area_id` vide.
- `FavoriteRoute` refuse une origine égale à la destination.
- Les ports et leurs doublures en mémoire existent.

---

### FLX-071 — Repository PostgreSQL : favoris
**Lot** L6 · **Dépend de** FLX-070, FLX-063 · **Taille** M (4 h) · **Priorité** M

**Critères d'acceptation**
- Ajouter deux fois le même arrêt pour le même utilisateur → `ErrAlreadyExists` (code `23505` traduit).
- Deux utilisateurs différents peuvent avoir le même arrêt en favori.
- La liste est triée par `created_at` décroissant et utilise `idx_favorite_places_user_created` (vérifié par `EXPLAIN` dans un test).
- Supprimer le favori d'un autre utilisateur est impossible : la requête filtre sur `user_id`, et renvoie `ErrNotFound`.

---

### FLX-072 — Cas d'usage : gestion des favoris
**Lot** L6 · **Dépend de** FLX-071 · **Taille** S (3 h) · **Priorité** M

**Critères d'acceptation**
- Tests unitaires avec doublures couvrant : ajout, ajout en double, liste vide, suppression, suppression d'un favori inexistant.
- Le service ne fait jamais confiance à un `user_id` venant du corps de la requête : il utilise celui du `context`.

---

### FLX-073 — Endpoints REST : favoris
**Lot** L6 · **Dépend de** FLX-072, FLX-066 · **Taille** M (5 h) · **Priorité** M

**Critères d'acceptation**
- Les 6 endpoints du contrat répondent (places et routes : liste, ajout, suppression).
- Sans cookie → 401 sur les 6.
- Ajout en double → 409.
- Suppression du favori d'autrui → 404, **jamais** 403 (ne pas révéler l'existence de la ressource).
- Test bout en bout : inscription → connexion → ajout → liste → suppression → liste vide.

---

## 10. EPIC 7 — Fil communautaire

### FLX-080 — Domaine social
**Lot** L7 · **Dépend de** FLX-025 · **Taille** S (3 h) · **Priorité** M

**Critères d'acceptation**
- Une publication sans texte **ni** image est refusée ; avec seulement une image, acceptée.
- Texte de plus de 2 000 caractères refusé ; commentaire de plus de 1 000 caractères refusé.
- Commentaire vide ou composé uniquement d'espaces refusé.

---

### FLX-081 — Port de transaction
**Lot** L7 · **Dépend de** FLX-023 · **Taille** M (4 h) · **Priorité** M

**À faire**
- `ports/out/transaction.go` : `TxManager.WithinTx(ctx, fn)`.
- Implémentation `pgx` plaçant la transaction dans le `context` ; les repositories la récupèrent, ou retombent sur le pool.
- Implémentation en mémoire exécutant simplement `fn(ctx)`.

**Critères d'acceptation**
- Une erreur renvoyée par `fn` provoque un `ROLLBACK` : un test écrit deux lignes, échoue sur la seconde, et vérifie qu'**aucune** n'est en base.
- Un succès provoque un `COMMIT`.
- Une panique dans `fn` provoque un `ROLLBACK` et la panique est propagée.
- Les transactions imbriquées réutilisent la transaction courante, sans en ouvrir une seconde.
- Aucun type `pgx` n'apparaît dans la signature du port.

---

### FLX-082 — Repository PostgreSQL : publications, commentaires, likes
**Lot** L7 · **Dépend de** FLX-081 · **Taille** L (7 h) · **Priorité** M

**À faire**
- Requêtes du §7 du schéma BDD : fil paginé par curseur avec `liked_by_me`, insertion de like avec `ON CONFLICT`, mise à jour des compteurs.

**Critères d'acceptation**
- La pagination par curseur ne saute ni ne duplique d'élément quand une publication est insérée entre deux pages — test explicite.
- `liked_by_me` est correct pour un utilisateur connecté, et toujours faux pour un visiteur (`$1 = NULL`).
- `EXPLAIN` de la requête de fil montre l'utilisation de `idx_posts_feed`, sans tri en mémoire.
- Une publication supprimée logiquement n'apparaît pas dans le fil, mais ses commentaires restent accessibles par identifiant direct.
- Les compteurs restent cohérents après 100 bascules de like concurrentes (test avec goroutines) : la requête de contrôle renvoie zéro ligne.

---

### FLX-083 — Cas d'usage : fil
**Lot** L7 · **Dépend de** FLX-082, FLX-080 · **Taille** M (5 h) · **Priorité** M

**Critères d'acceptation**
- Publier, lister, liker, commenter, supprimer : chacun couvert par un test unitaire avec doublures.
- Liker deux fois de suite annule le like (bascule), avec le compteur correct.
- Modifier ou supprimer la publication d'autrui renvoie `ErrForbidden`.
- Commenter une publication inexistante renvoie `ErrNotFound`.

---

### FLX-084 — Endpoints REST : fil
**Lot** L7 · **Dépend de** FLX-083, FLX-066 · **Taille** M (6 h) · **Priorité** M

**Critères d'acceptation**
- `GET /posts` fonctionne **avec et sans** cookie, et `liked_by_me` diffère en conséquence.
- `POST /posts` sans cookie → 401.
- `limit` > 50 est ramené à 50 ; `limit` invalide → 400.
- Un curseur malformé → 400, jamais 500.
- `DELETE /posts/{id}` d'autrui → 403 ou 404 selon la règle retenue, documentée.
- Test bout en bout : 2 utilisateurs, publication, commentaire croisé, likes, pagination sur 3 pages.

---

### FLX-085 — Cohérence des compteurs
**Lot** L7 · **Dépend de** FLX-084 · **Taille** S (2 h) · **Priorité** S

**À faire**
- Intégrer la requête de contrôle (§7 du schéma BDD) comme test d'intégration systématique.
- Une commande `make check-counters` pour l'exécuter à la main.

**Critères d'acceptation**
- Le test passe après le scénario complet de FLX-084.
- Retirer volontairement la mise à jour du compteur dans le code fait **échouer** le test.

> 🏁 **Jalon J4 atteint.** L'API est complète.

---

## 11. EPIC 8 — Application mobile

### FLX-090 — Importer et remettre à niveau le client
**Lot** L8 · **Dépend de** FLX-016 · **Taille** M (4 h) · **Priorité** M

**À faire**
- Copier `flyxy/client_mobile` dans `flyxy_training/client_mobile`, sans l'historique ni les artefacts de build.
- `flutter pub get`, `flutter pub outdated`, mise à jour des dépendances mineures.
- `analysis_options.yaml` durci : `flutter_lints` + règles complémentaires.
- Supprimer les fichiers morts (`.logo_backup`, captures, scripts Python).

**Critères d'acceptation**
- `flutter analyze` ne renvoie aucun avertissement.
- `flutter run` démarre sur simulateur iOS et émulateur Android.
- `git status` est propre après un build.
- Aucun artefact de build versionné.

---

### FLX-091 — Introduire la couche Repository et l'ApiClient
**Lot** L8 · **Dépend de** FLX-090 · **Taille** L (8 h) · **Priorité** M

**Objectif.** Appliquer la décision §11 de la conception : les ViewModels
cessent d'appeler Dio directement.

**À faire**
- `lib/data/api_client.dart` : Dio configuré, intercepteurs (cookies, journalisation en debug, traduction des erreurs).
- `lib/data/repositories/` : un repository par domaine, exposant des **interfaces**.
- Les ViewModels dépendent des interfaces, injectées par Provider.

**Critères d'acceptation**
- `grep -r "package:dio" lib/viewmodels/` ne renvoie **rien**.
- `grep -r "http" lib/views/` ne renvoie rien.
- Chaque repository a une implémentation factice utilisable en test.
- Un test de ViewModel tourne sans réseau.

---

### FLX-092 — État standard des ViewModels
**Lot** L8 · **Dépend de** FLX-091 · **Taille** M (4 h) · **Priorité** M

**À faire**
- `BaseViewModel` avec `ViewState`, `errorMessage`, `lastUpdatedAt`, `isInitialLoad` (§5.2 de l'UI/UX).
- Widget `ErrorBanner` réutilisable.
- Widgets squelettes aux dimensions réelles des cartes.

**Critères d'acceptation**
- Un rafraîchissement silencieux ne repasse jamais par `loading` — test de ViewModel vérifiant la séquence d'états.
- Une erreur avec données présentes affiche un bandeau, pas un écran d'erreur.
- Le premier chargement affiche des squelettes, sans saut de mise en page quand les données arrivent.

---

### FLX-093 — Accueil branché sur la nouvelle API
**Lot** L8 · **Dépend de** FLX-092, FLX-049 · **Taille** L (8 h) · **Priorité** M

**À faire**
- Modèles `Station` / `Departure` alignés sur le nouveau contrat.
- `TransportViewModel` : géolocalisation, chargement, minuterie 30 s, cycle de vie de l'application.
- Carte, feuille glissante à trois positions, cartes de départ, horodatage « il y a N s ».

**Critères d'acceptation**
- Les départs affichés proviennent de `/stations/nearby`.
- Le temps d'attente est recalculé **chaque seconde côté client** à partir de `expected_time` (EF-06) — vérifié en laissant l'écran ouvert 3 minutes sans rafraîchissement réseau.
- Moins de 60 s → « à l'approche ».
- Passage en arrière-plan → la minuterie s'arrête ; retour → rafraîchissement immédiat.
- Localisation refusée → encart explicatif, la recherche reste utilisable.
- API coupée → bandeau, les données précédentes restent affichées (P5).
- Aucun `setState` portant de l'état métier dans les widgets.

---

### FLX-094 — Recherche et fiche d'arrêt
**Lot** L8 · **Dépend de** FLX-093, FLX-050 · **Taille** M (6 h) · **Priorité** M

**Critères d'acceptation**
- Autocomplétion à partir de 2 caractères, anti-rebond de 250 ms vérifié (une seule requête pour une frappe continue).
- Résultats groupés en Arrêts / Adresses, avec les badges de lignes.
- Historique des 5 dernières recherches.
- La saisie vocale ouvre l'écoute et lance la recherche en fin de phrase ; un échec ramène au clavier sans blocage.
- La fiche d'arrêt groupe les lignes par mode.

---

### FLX-095 — Authentification et compte
**Lot** L8 · **Dépend de** FLX-091, FLX-067 · **Taille** M (6 h) · **Priorité** M

**Critères d'acceptation**
- Inscription, connexion, déconnexion fonctionnent de bout en bout contre l'API locale.
- Le cookie est persisté : fermer et rouvrir l'application garde la session.
- La déconnexion vide le bocal à cookies et réinitialise tous les ViewModels.
- La suppression de compte demande le mot de passe et une confirmation.
- Un 401 inattendu renvoie proprement vers la connexion, sans boucle.

---

### FLX-096 — Favoris
**Lot** L8 · **Dépend de** FLX-095, FLX-073 · **Taille** M (5 h) · **Priorité** M

**Critères d'acceptation**
- L'étoile se remplit immédiatement (optimiste) et revient en arrière si l'appel échoue.
- Chaque arrêt favori affiche son prochain passage en direct.
- Non connecté : l'appui sur l'étoile propose la connexion, puis **termine l'ajout** une fois connecté (§4.3 de l'UI/UX).
- Glissement pour supprimer, appui long pour renommer.

---

### FLX-097 — Fil communautaire
**Lot** L8 · **Dépend de** FLX-095, FLX-084 · **Taille** L (8 h) · **Priorité** M

**Critères d'acceptation**
- Pagination par curseur, chargement à l'approche du bas, sans doublon ni saut.
- Like optimiste avec retour en arrière sur échec.
- Lecture possible sans compte ; publier déclenche la connexion.
- Envoi d'image avec compression avant envoi, et indicateur de progression.
- Tirer vers le bas recharge la première page sans dupliquer.

---

### FLX-098 — Itinéraire et détail de course
**Lot** L8 · **Dépend de** FLX-094, FLX-050 · **Taille** M (6 h) · **Priorité** C

**Critères d'acceptation**
- Saisie origine/destination avec « Ma position » proposée en premier.
- Résultats : durée, heures, correspondances, frise des badges de lignes.
- Détail : sections, arrêts intermédiaires dépliables, temps de marche.

---

### FLX-099 — Accessibilité
**Lot** L8 · **Dépend de** FLX-097 · **Taille** M (5 h) · **Priorité** S

**À faire**
- Appliquer le §6 de l'UI/UX, écran par écran.

**Critères d'acceptation**
- VoiceOver lit une carte de départ comme une phrase complète et compréhensible.
- Toutes les cibles tactiles font au moins 44 × 44 pt (vérifié avec l'inspecteur Flutter).
- L'application reste utilisable à 200 % de taille de texte, sans troncature ni chevauchement.
- Les couleurs du design system passent le contraste 4,5:1 — calcul consigné dans une note.
- Retard et suppression sont signalés autrement que par la seule couleur.
- « Réduire les animations » du système est respecté.

---

### FLX-100 — Tests mobiles
**Lot** L8 · **Dépend de** FLX-097 · **Taille** M (6 h) · **Priorité** S

**Critères d'acceptation**
- Chaque ViewModel a des tests couvrant : chargement initial, succès, erreur réseau, rafraîchissement silencieux.
- Tests de widget sur l'accueil, la fiche d'arrêt et le fil, avec repositories factices.
- Un test vérifie que le temps d'attente se recalcule avec une horloge avancée artificiellement.
- `flutter test` passe dans la CI (job de FLX-034).

> 🏁 **Jalon J5 atteint.**

---

## 12. EPIC 9 — Déploiement continu

### FLX-110 — Build multi-arch et publication d'image
**Lot** L9 · **Dépend de** FLX-035 · **Taille** M (5 h) · **Priorité** M

**À faire**
- `.github/workflows/cd.yml`, déclenché sur fusion dans `main`.
- `docker buildx` pour `linux/amd64` et `linux/arm64`.
- Étiquettes `ghcr.io/<owner>/flyxy-api:<sha>` et `:latest`.
- Cache de build GitHub Actions.

**Critères d'acceptation**
- Une fusion dans `main` publie une image visible dans GHCR.
- `docker manifest inspect` montre les deux architectures.
- L'image porte le SHA du commit, et pas uniquement `latest`.
- Un second build sans changement de dépendances est nettement plus rapide (cache effectif).

---

### FLX-111 — Composition de production
**Lot** L9 · **Dépend de** FLX-110 · **Taille** M (4 h) · **Priorité** M

**À faire**
- `docker-compose.prod.yml` : `db`, `migrate`, `api`, reverse proxy avec TLS.
- L'image `api` est **tirée du registre**, jamais construite sur la cible.
- Secrets fournis par un `.env` présent sur la machine cible, hors dépôt.
- Politique de redémarrage `unless-stopped`, limites mémoire et CPU.

**Critères d'acceptation**
- La machine cible n'a **ni Go, ni le code source** : seulement Docker et le fichier de composition.
- `docker compose -f docker-compose.prod.yml up -d` démarre la pile complète.
- Le volume de données est distinct de celui de développement.
- L'API n'est pas exposée directement : seul le reverse proxy écoute sur 443.

---

### FLX-112 — Déploiement automatisé
**Lot** L9 · **Dépend de** FLX-111 · **Taille** M (5 h) · **Priorité** M

**À faire**
- Job de déploiement : SSH vers la cible, `docker compose pull`, migration en job dédié, puis `up -d api`.
- Attente active de `/readyz` à 200, pendant 60 s maximum.
- Secrets dans GitHub Secrets ; aucune valeur en clair dans le workflow.

**Critères d'acceptation**
- Une fusion dans `main` met à jour la cible sans aucune action manuelle.
- Les migrations sont appliquées **avant** le démarrage de la nouvelle version.
- Le job échoue si `/readyz` ne répond pas dans le délai.
- Les journaux du workflow ne contiennent aucun secret.
- Le temps total entre la fusion et la mise en ligne est mesuré et noté.

---

### FLX-113 — Retour arrière automatique
**Lot** L9 · **Dépend de** FLX-112 · **Taille** M (4 h) · **Priorité** S

**À faire**
- Mémoriser l'étiquette déployée précédemment.
- En cas d'échec de la vérification de santé : redéployer l'étiquette précédente, puis faire échouer le job bruyamment.

**Critères d'acceptation**
- Déployer volontairement une version qui ne démarre pas déclenche le retour arrière, et le service reste **disponible**.
- Le job est marqué en échec malgré le retour arrière réussi.
- La durée totale d'indisponibilité est inférieure à 90 s, mesurée.

---

### FLX-114 — Sauvegarde et restauration
**Lot** L10 · **Dépend de** FLX-111 · **Taille** M (4 h) · **Priorité** M

**À faire**
- Tâche planifiée de `pg_dump -Fc` quotidien, rotation sur 7 jours, dans un volume dédié.
- Script de restauration documenté.

**Critères d'acceptation**
- Une sauvegarde est produite automatiquement et datée.
- **La restauration est effectivement testée** : restaurer une sauvegarde sur une base vierge, puis `make migrate-up`, puis vérifier que les données sont là. Une sauvegarde jamais restaurée ne compte pas (§10 du schéma BDD).
- La procédure de restauration tient en moins de 10 lignes dans le `README`.
- Les sauvegardes ne sont pas dans le dépôt.

---

## 13. EPIC 10 — Exploitation et recette

### FLX-120 — Corrélation de bout en bout et masquage
**Lot** L11 · **Dépend de** FLX-112 · **Taille** S (3 h) · **Priorité** S

**Critères d'acceptation**
- Le client mobile envoie un `X-Request-Id` que le serveur réutilise s'il est présent.
- Une erreur affichée dans l'application montre un identifiant permettant de retrouver la ligne de journal correspondante.
- Un test vérifie qu'aucun champ sensible (mot de passe, jeton, clé PRIM, email complet) n'apparaît dans les journaux.
- Les coordonnées GPS journalisées sont arrondies à 2 décimales.

---

### FLX-121 — Durcissement HTTP
**Lot** L11 · **Dépend de** FLX-112 · **Taille** M (4 h) · **Priorité** S

**À faire**
- Limitation de débit en mémoire : 60 requêtes/minute par IP, 10/minute sur `/auth/*`.
- CORS restreint à `ALLOWED_ORIGINS`, sans joker.
- En-têtes de sécurité : `X-Content-Type-Options`, `X-Frame-Options`, `Referrer-Policy`, `Strict-Transport-Security`.
- Taille maximale du corps de requête.

**Critères d'acceptation**
- La 61ᵉ requête en une minute renvoie 429 avec un en-tête `Retry-After`.
- 11 tentatives de connexion en une minute depuis la même IP sont bloquées.
- Une origine non autorisée est refusée par CORS.
- Un corps de 50 Mo est rejeté sans saturer la mémoire du serveur.

---

### FLX-122 — Recette finale
**Lot** L11 · **Dépend de** FLX-100, FLX-113, FLX-121 · **Taille** M (5 h) · **Priorité** M

**Objectif.** Vérifier un par un les **7 critères d'acceptation globaux** du §9
du CDC.

**À faire**
- Reprendre les 7 critères, les tester explicitement, consigner le résultat dans `docs/06_recette.md`.
- Pour le critère 7 (substituabilité de la persistance) : démontrer qu'un adapter en mémoire permet de faire tourner l'API sans PostgreSQL.
- Noter les écarts et créer un ticket pour chacun.

**Critères d'acceptation**
- `docs/06_recette.md` existe, avec un verdict par critère et une preuve (commande, capture, extrait de journal).
- Tout écart constaté a un ticket ouvert.

---

### FLX-123 — Documentation opérationnelle finale
**Lot** L11 · **Dépend de** FLX-122 · **Taille** S (3 h) · **Priorité** M

**À faire**
- `README` racine complet : démarrage, variables d'environnement, commandes, architecture en une image, dépannage des 5 problèmes les plus probables.
- Mettre à jour les documents de conception là où le code a divergé.
- Un bilan court : ce qui a été appris, ce qui serait fait autrement.

**Critères d'acceptation**
- Un tiers peut démarrer le projet et comprendre l'architecture en lisant uniquement le `README`.
- Aucune divergence entre la documentation et le code sur les décisions structurantes.
- Le bilan est écrit et honnête, échecs compris.

> 🏁 **Jalon J6 atteint. Projet terminé.**

---

## 14. Tableau récapitulatif

À copier dans un tableau de bord (GitHub Projects, Jira, Notion).

| Ticket | Titre | Epic | Dépend de | Taille | Prio |
|---|---|---|---|---|---|
| FLX-001 | Initialiser le dépôt et la structure monorepo | 0 | — | S | M |
| FLX-002 | Poser les conventions de contribution | 0 | 001 | S | S |
| FLX-003 | Makefile et fichiers d'environnement d'exemple | 0 | 001 | XS | M |
| FLX-010 | Dockerfile de production de l'API | 1 | 003 | M | M |
| FLX-011 | Dockerfile de développement, rechargement à chaud | 1 | 010 | S | S |
| FLX-012 | Service PostgreSQL dans la composition | 1 | 003 | M | M |
| FLX-013 | Service de migration et 2 premières migrations | 1 | 012 | M | M |
| FLX-014 | Migrations favoris, social, déclencheur | 1 | 013 | M | M |
| FLX-015 | Jeu de données de développement | 1 | 014 | S | S |
| FLX-016 | Image Docker Flutter pour la CI | 1 | 003 | M | S |
| FLX-017 | Composition complète et outillage | 1 | 011,013,016 | M | M |
| FLX-018 | Valider le démarrage sur machine vierge | 1 | 015,017 | S | M |
| FLX-020 | Module Go, arborescence, configuration validée | 2 | 010 | M | M |
| FLX-021 | Journalisation structurée et corrélation | 2 | 020 | S | M |
| FLX-022 | Serveur HTTP, arrêt propre, /healthz | 2 | 021 | M | M |
| FLX-023 | Pool pgx et /readyz | 2 | 022,013 | M | M |
| FLX-024 | Erreurs du domaine et format uniforme | 2 | 022 | S | M |
| FLX-025 | Test d'architecture | 2 | 020 | S | M |
| FLX-030 | CI : format et analyse statique | 3 | 025 | S | M |
| FLX-031 | Tests unitaires et seuil de couverture | 3 | 030 | S | M |
| FLX-032 | Tests d'intégration sur PostgreSQL éphémère | 3 | 031 | M | M |
| FLX-033 | Scan de secrets et build d'image | 3 | 030 | S | M |
| FLX-034 | Job mobile dans la CI | 3 | 016,030 | S | S |
| FLX-035 | Protection de la branche principale | 3 | 031,032,033 | XS | M |
| FLX-040 | Domaine : Location | 4 | 025 | S | M |
| FLX-041 | Domaine : Departure, Station, énumérations | 4 | 040 | M | M |
| FLX-042 | Domaine : filtrage des départs | 4 | 041 | S | M |
| FLX-043 | Ports du contexte transport | 4 | 042 | S | M |
| FLX-044 | Cas d'usage : départs à proximité | 4 | 043 | M | M |
| FLX-045 | Adapter Navitia : modèle et parsing | 4 | 041 | M | M |
| FLX-046 | Adapter PRIM : client HTTP | 4 | 045 | M | M |
| FLX-047 | Concurrence bornée et cache du référentiel | 4 | 046 | M | S |
| FLX-048 | Adapter de fixtures (mode hors ligne) | 4 | 045 | S | S |
| FLX-049 | Endpoint : départs à proximité | 4 | 044,046,024 | M | M |
| FLX-050 | Endpoints transport restants | 4 | 049 | L | S |
| FLX-060 | Domaine : Email, Password, User | 5 | 025 | M | M |
| FLX-061 | Ports du contexte account | 5 | 060 | S | M |
| FLX-062 | Adapters sécurité : bcrypt et JWT | 5 | 061 | M | M |
| FLX-063 | Repository PostgreSQL : utilisateurs | 5 | 061,023 | M | M |
| FLX-064 | Cas d'usage : inscription | 5 | 062,063 | S | M |
| FLX-065 | Cas d'usage : connexion et cookie | 5 | 064 | M | M |
| FLX-066 | Middleware d'authentification | 5 | 065 | S | M |
| FLX-067 | Profil : lecture, modification, suppression | 5 | 066 | M | M |
| FLX-068 | Port MediaStore et envoi d'avatar | 5 | 067 | M | C |
| FLX-070 | Domaine et ports des favoris | 6 | 060 | S | M |
| FLX-071 | Repository PostgreSQL : favoris | 6 | 070,063 | M | M |
| FLX-072 | Cas d'usage : gestion des favoris | 6 | 071 | S | M |
| FLX-073 | Endpoints REST : favoris | 6 | 072,066 | M | M |
| FLX-080 | Domaine social | 7 | 025 | S | M |
| FLX-081 | Port de transaction | 7 | 023 | M | M |
| FLX-082 | Repository PostgreSQL : fil | 7 | 081 | L | M |
| FLX-083 | Cas d'usage : fil | 7 | 082,080 | M | M |
| FLX-084 | Endpoints REST : fil | 7 | 083,066 | M | M |
| FLX-085 | Cohérence des compteurs | 7 | 084 | S | S |
| FLX-090 | Importer et remettre à niveau le client | 8 | 016 | M | M |
| FLX-091 | Couche Repository et ApiClient | 8 | 090 | L | M |
| FLX-092 | État standard des ViewModels | 8 | 091 | M | M |
| FLX-093 | Accueil branché sur la nouvelle API | 8 | 092,049 | L | M |
| FLX-094 | Recherche et fiche d'arrêt | 8 | 093,050 | M | M |
| FLX-095 | Authentification et compte | 8 | 091,067 | M | M |
| FLX-096 | Favoris | 8 | 095,073 | M | M |
| FLX-097 | Fil communautaire | 8 | 095,084 | L | M |
| FLX-098 | Itinéraire et détail de course | 8 | 094,050 | M | C |
| FLX-099 | Accessibilité | 8 | 097 | M | S |
| FLX-100 | Tests mobiles | 8 | 097 | M | S |
| FLX-110 | Build multi-arch et publication | 9 | 035 | M | M |
| FLX-111 | Composition de production | 9 | 110 | M | M |
| FLX-112 | Déploiement automatisé | 9 | 111 | M | M |
| FLX-113 | Retour arrière automatique | 9 | 112 | M | S |
| FLX-114 | Sauvegarde et restauration | 9 | 111 | M | M |
| FLX-120 | Corrélation de bout en bout et masquage | 10 | 112 | S | S |
| FLX-121 | Durcissement HTTP | 10 | 112 | M | S |
| FLX-122 | Recette finale | 10 | 100,113,121 | M | M |
| FLX-123 | Documentation opérationnelle finale | 10 | 122 | S | M |

---

## 15. Par où commencer, concrètement

Tes trois prochaines séances :

1. **FLX-001, FLX-002, FLX-003** — environ 5 h. Dépôt propre, conventions, Makefile. Pas de code, et c'est voulu.
2. **FLX-010** — environ 4 h. Le Dockerfile de l'API. C'est ton premier vrai apprentissage Docker : tu ne passes au suivant que quand l'image fait moins de 25 Mo et n'a pas de shell.
3. **FLX-012, FLX-013** — environ 7 h. PostgreSQL et les deux premières migrations. À la fin, tu auras une table `users` qui **refuse** les données invalides, ce que la version SQLite actuelle de Flyxy ne fait pas.

Une règle à tenir : **ne commence aucun ticket de l'epic 4 avant d'avoir fini
l'epic 3.** La tentation d'écrire du code métier tout de suite sera forte. Le
socle est précisément ce que tu n'as pas eu l'occasion de construire sur Flyxy,
et c'est ce que tu es venu apprendre.
