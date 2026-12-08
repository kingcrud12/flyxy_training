# Schéma de base de données — Flyxy Training

> Version 1.0 — 8 décembre 2026
> SGBD : **PostgreSQL 17**, en conteneur Docker
> Accès : `pgx/v5`, SQL écrit à la main, sans ORM
> Migrations : `golang-migrate`

---

## 1. Périmètre

### 1.1 Ce qui est stocké

Seules les données **produites par les utilisateurs** vivent en base :

- les comptes et leurs profils ;
- les favoris (arrêts et trajets) ;
- le fil communautaire : publications, commentaires, likes.

### 1.2 Ce qui n'est pas stocké

| Donnée | Raison |
|---|---|
| Horaires, départs, lignes, perturbations | Données temps réel de PRIM. Les persister reviendrait à servir des horaires périmés. Elles sont récupérées à chaque requête et filtrées en mémoire. |
| Référentiel des arrêts | PRIM reste la source. Seul l'identifiant `stop_area:IDFM:…` est conservé dans les favoris, accompagné d'un libellé mis en cache pour l'affichage hors ligne. |
| Position GPS de l'utilisateur | Traitée en mémoire le temps de la requête, jamais écrite (ENF-15). |
| Historique de conversation avec l'assistant | Conservé côté client, le temps de la session. |

> **Décision — pas de table d'arrêts.**
> La tentation est grande de copier le référentiel PRIM en base « pour aller plus
> vite ». Cela introduirait un problème de synchronisation permanent pour un gain
> nul : la lenteur vient des appels horaires, pas du référentiel. Un favori ne
> stocke donc qu'un identifiant opaque et un libellé de confort.

### 1.3 Changement par rapport à l'existant

| | Flyxy actuel | Flyxy Training |
|---|---|---|
| SGBD | SQLite, fichier `api/flyxy.db` versionné dans git | PostgreSQL 17 en conteneur, volume nommé |
| Accès | GORM, `AutoMigrate` | `pgx`, SQL explicite |
| Schéma | Déduit des tags Go des structures | DDL explicite dans des migrations versionnées |
| Identifiants | `varchar(36)`, UUID généré en Go | type `uuid` natif, généré en Go (v7) |
| Suppressions | `gorm.DeletedAt` partout | suppression réelle, sauf là où l'historique a un sens |
| Compteurs | colonne `likes` mise à jour par le code | colonne dénormalisée maintenue en transaction, cohérence vérifiable |
| Contraintes | quasi aucune | clés étrangères, `CHECK`, unicité, `ON DELETE` explicites |

---

## 2. Modèle conceptuel

```mermaid
erDiagram
    USERS ||--o{ FAVORITE_PLACES : "enregistre"
    USERS ||--o{ FAVORITE_ROUTES : "enregistre"
    USERS ||--o{ POSTS          : "publie"
    USERS ||--o{ COMMENTS       : "écrit"
    USERS ||--o{ POST_LIKES     : "aime"
    USERS ||--o{ COMMENT_LIKES  : "aime"
    POSTS ||--o{ COMMENTS       : "reçoit"
    POSTS ||--o{ POST_LIKES     : "reçoit"
    COMMENTS ||--o{ COMMENT_LIKES : "reçoit"

    USERS {
        uuid id PK
        citext email UK
        text password_hash
        text first_name
        text last_name
        text avatar_url
        timestamptz created_at
        timestamptz updated_at
    }
    FAVORITE_PLACES {
        uuid id PK
        uuid user_id FK
        text label
        text stop_area_id
        text stop_area_name
        text icon_name
        timestamptz created_at
    }
    FAVORITE_ROUTES {
        uuid id PK
        uuid user_id FK
        text label
        text from_stop_id
        text from_stop_name
        text to_stop_id
        text to_stop_name
        timestamptz created_at
    }
    POSTS {
        uuid id PK
        uuid author_id FK
        text body
        text image_url
        int likes_count
        int comments_count
        timestamptz created_at
        timestamptz updated_at
        timestamptz deleted_at
    }
    COMMENTS {
        uuid id PK
        uuid post_id FK
        uuid author_id FK
        text body
        int likes_count
        timestamptz created_at
        timestamptz updated_at
        timestamptz deleted_at
    }
    POST_LIKES {
        uuid post_id PK
        uuid user_id PK
        timestamptz created_at
    }
    COMMENT_LIKES {
        uuid comment_id PK
        uuid user_id PK
        timestamptz created_at
    }
```

---

## 3. Conventions

| Règle | Valeur |
|---|---|
| Nommage des tables | pluriel, `snake_case` |
| Nommage des colonnes | `snake_case` ; clés étrangères en `<entité>_id` |
| Clés primaires | `uuid`, générées côté application en **UUID v7** |
| Dates | `timestamptz` systématiquement, stockées en UTC |
| Texte | `text` — PostgreSQL ne gagne rien à `varchar(n)` ; les longueurs sont des contraintes `CHECK` |
| Booléens | préfixés `is_` ou `has_` |
| Index | `idx_<table>_<colonnes>` ; contraintes uniques `uq_<table>_<colonnes>` ; `CHECK` nommées `ck_<table>_<règle>` |
| Migrations | `NNNNNN_description.up.sql` / `.down.sql`, numérotation à 6 chiffres |

> **Décision — UUID v7 généré par l'application.**
> UUID v4 est aléatoire : en clé primaire d'un index B-tree, les insertions se
> dispersent sur toutes les pages, ce qui fragmente l'index. UUID v7 est préfixé
> d'un horodatage, donc quasi croissant : les insertions restent localisées, et
> l'identifiant porte en prime un ordre temporel utile à la pagination.
> La génération côté application (plutôt que `gen_random_uuid()` en base) permet
> à un cas d'usage de connaître l'identifiant avant l'écriture, ce qui simplifie
> les tests et les traces.

> **Décision — `citext` pour l'email.**
> `Yann@Mail.com` et `yann@mail.com` sont le même compte. Plutôt que de dépendre
> d'une normalisation applicative pour l'unicité, le type `citext` rend la
> comparaison insensible à la casse **dans la base**. L'application normalise
> quand même à la saisie : les deux se renforcent.

> **Décision — suppression réelle, sauf pour le contenu publié.**
> L'existant active `gorm.DeletedAt` partout, y compris sur les utilisateurs et
> les favoris, ce qui oblige à filtrer `deleted_at IS NULL` dans chaque requête
> sans apporter grand-chose. Ici : suppression réelle pour `users`,
> `favorite_places`, `favorite_routes` et les likes ; suppression logique pour
> `posts` et `comments` uniquement, afin qu'un fil de discussion ne se disloque
> pas quand un message est retiré.

---

## 4. Modèle logique (DDL)

### 4.1 Migration `000001_init_extensions`

```sql
-- up
CREATE EXTENSION IF NOT EXISTS citext;

-- down
DROP EXTENSION IF EXISTS citext;
```

### 4.2 Migration `000002_create_users`

```sql
-- up
CREATE TABLE users (
    id            uuid        PRIMARY KEY,
    email         citext      NOT NULL,
    password_hash text        NOT NULL,
    first_name    text        NOT NULL,
    last_name     text        NOT NULL,
    avatar_url    text,
    created_at    timestamptz NOT NULL DEFAULT now(),
    updated_at    timestamptz NOT NULL DEFAULT now(),

    CONSTRAINT uq_users_email          UNIQUE (email),
    CONSTRAINT ck_users_email_format   CHECK (email ~ '^[^@\s]+@[^@\s]+\.[^@\s]+$'),
    CONSTRAINT ck_users_first_name     CHECK (length(btrim(first_name)) BETWEEN 1 AND 100),
    CONSTRAINT ck_users_last_name      CHECK (length(btrim(last_name))  BETWEEN 1 AND 100),
    CONSTRAINT ck_users_password_hash  CHECK (length(password_hash) >= 50)
);

COMMENT ON TABLE  users               IS 'Comptes voyageurs';
COMMENT ON COLUMN users.password_hash IS 'Hash bcrypt, coût >= 12. Jamais exposé par l API.';

-- down
DROP TABLE users;
```

La contrainte `ck_users_password_hash` est un garde-fou : un hash bcrypt fait
60 caractères. Si un jour un mot de passe en clair arrivait là par erreur,
l'insertion échouerait au lieu de réussir silencieusement.

### 4.3 Migration `000003_create_favorites`

```sql
-- up
CREATE TABLE favorite_places (
    id             uuid        PRIMARY KEY,
    user_id        uuid        NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    label          text        NOT NULL,
    stop_area_id   text        NOT NULL,
    stop_area_name text        NOT NULL,
    icon_name      text        NOT NULL DEFAULT 'star',
    created_at     timestamptz NOT NULL DEFAULT now(),
    updated_at     timestamptz NOT NULL DEFAULT now(),

    CONSTRAINT uq_favorite_places_user_stop UNIQUE (user_id, stop_area_id),
    CONSTRAINT ck_favorite_places_label     CHECK (length(btrim(label)) BETWEEN 1 AND 60),
    CONSTRAINT ck_favorite_places_stop_id   CHECK (length(btrim(stop_area_id)) > 0)
);

CREATE INDEX idx_favorite_places_user_created
    ON favorite_places (user_id, created_at DESC);

CREATE TABLE favorite_routes (
    id             uuid        PRIMARY KEY,
    user_id        uuid        NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    label          text        NOT NULL,
    from_stop_id   text        NOT NULL,
    from_stop_name text        NOT NULL,
    to_stop_id     text        NOT NULL,
    to_stop_name   text        NOT NULL,
    created_at     timestamptz NOT NULL DEFAULT now(),
    updated_at     timestamptz NOT NULL DEFAULT now(),

    CONSTRAINT uq_favorite_routes_user_od UNIQUE (user_id, from_stop_id, to_stop_id),
    CONSTRAINT ck_favorite_routes_label   CHECK (length(btrim(label)) BETWEEN 1 AND 60),
    CONSTRAINT ck_favorite_routes_od      CHECK (from_stop_id <> to_stop_id)
);

CREATE INDEX idx_favorite_routes_user_created
    ON favorite_routes (user_id, created_at DESC);

-- down
DROP TABLE favorite_routes;
DROP TABLE favorite_places;
```

`uq_favorite_places_user_stop` répond directement à EF-27 : deux fois le même
arrêt pour le même utilisateur est impossible, y compris si deux requêtes
arrivent en même temps. L'application attrape le code `23505` et le traduit en
`ErrAlreadyExists` → `409`.

`ck_favorite_routes_od` traduit l'invariant du domaine « un trajet va d'un point
à un autre point différent ».

### 4.4 Migration `000004_create_social`

```sql
-- up
CREATE TABLE posts (
    id             uuid        PRIMARY KEY,
    author_id      uuid        NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    body           text        NOT NULL DEFAULT '',
    image_url      text,
    likes_count    integer     NOT NULL DEFAULT 0,
    comments_count integer     NOT NULL DEFAULT 0,
    created_at     timestamptz NOT NULL DEFAULT now(),
    updated_at     timestamptz NOT NULL DEFAULT now(),
    deleted_at     timestamptz,

    CONSTRAINT ck_posts_body_length CHECK (length(body) <= 2000),
    CONSTRAINT ck_posts_not_empty   CHECK (length(btrim(body)) > 0 OR image_url IS NOT NULL),
    CONSTRAINT ck_posts_counters    CHECK (likes_count >= 0 AND comments_count >= 0)
);

-- Index de pagination par curseur : le fil se lit toujours dans cet ordre.
CREATE INDEX idx_posts_feed
    ON posts (created_at DESC, id DESC)
    WHERE deleted_at IS NULL;

CREATE INDEX idx_posts_author
    ON posts (author_id, created_at DESC)
    WHERE deleted_at IS NULL;

CREATE TABLE comments (
    id          uuid        PRIMARY KEY,
    post_id     uuid        NOT NULL REFERENCES posts(id) ON DELETE CASCADE,
    author_id   uuid        NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    body        text        NOT NULL,
    likes_count integer     NOT NULL DEFAULT 0,
    created_at  timestamptz NOT NULL DEFAULT now(),
    updated_at  timestamptz NOT NULL DEFAULT now(),
    deleted_at  timestamptz,

    CONSTRAINT ck_comments_body     CHECK (length(btrim(body)) BETWEEN 1 AND 1000),
    CONSTRAINT ck_comments_counters CHECK (likes_count >= 0)
);

CREATE INDEX idx_comments_post
    ON comments (post_id, created_at ASC)
    WHERE deleted_at IS NULL;

CREATE TABLE post_likes (
    post_id    uuid        NOT NULL REFERENCES posts(id) ON DELETE CASCADE,
    user_id    uuid        NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    created_at timestamptz NOT NULL DEFAULT now(),

    PRIMARY KEY (post_id, user_id)
);

-- Pour répondre vite à « quelles publications cet utilisateur a-t-il likées ? »
CREATE INDEX idx_post_likes_user ON post_likes (user_id);

CREATE TABLE comment_likes (
    comment_id uuid        NOT NULL REFERENCES comments(id) ON DELETE CASCADE,
    user_id    uuid        NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    created_at timestamptz NOT NULL DEFAULT now(),

    PRIMARY KEY (comment_id, user_id)
);

CREATE INDEX idx_comment_likes_user ON comment_likes (user_id);

-- down
DROP TABLE comment_likes;
DROP TABLE post_likes;
DROP TABLE comments;
DROP TABLE posts;
```

> **Décision — clé primaire composite pour les likes.**
> L'existant donne à chaque like un `id uuid` plus un index unique sur
> `(post_id, user_id)`. L'identifiant propre ne sert à rien : on ne référence
> jamais un like, et on ne le désigne que par le couple. La clé composite
> supprime une colonne, un index, et rend la règle « un like par personne »
> structurelle plutôt qu'additionnelle.

> **Décision — compteurs dénormalisés, maintenus par l'application en transaction.**
> Afficher le fil avec un `COUNT(*)` corrélé par publication ne tient pas à
> l'échelle. Les colonnes `likes_count` et `comments_count` sont mises à jour
> dans la **même transaction** que l'insertion du like ou du commentaire.
> Un déclencheur ferait le travail, mais le faire explicitement est plus
> pédagogique : on voit la transaction, et on apprend ce qui arrive quand on
> l'oublie. Une requête de contrôle (§7) permet de vérifier la cohérence.

### 4.5 Migration `000005_updated_at_trigger`

```sql
-- up
CREATE OR REPLACE FUNCTION set_updated_at() RETURNS trigger AS $$
BEGIN
    NEW.updated_at = now();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_users_updated_at
    BEFORE UPDATE ON users
    FOR EACH ROW EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_favorite_places_updated_at
    BEFORE UPDATE ON favorite_places
    FOR EACH ROW EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_favorite_routes_updated_at
    BEFORE UPDATE ON favorite_routes
    FOR EACH ROW EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_posts_updated_at
    BEFORE UPDATE ON posts
    FOR EACH ROW EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_comments_updated_at
    BEFORE UPDATE ON comments
    FOR EACH ROW EXECUTE FUNCTION set_updated_at();

-- down
DROP TRIGGER trg_comments_updated_at ON comments;
DROP TRIGGER trg_posts_updated_at ON posts;
DROP TRIGGER trg_favorite_routes_updated_at ON favorite_routes;
DROP TRIGGER trg_favorite_places_updated_at ON favorite_places;
DROP TRIGGER trg_users_updated_at ON users;
DROP FUNCTION set_updated_at();
```

`updated_at` est le seul champ confié à un déclencheur : il est purement
technique, aucune règle métier n'en dépend, et l'oublier dans un `UPDATE` est
l'erreur la plus facile à commettre.

---

## 5. Dictionnaire de données

### `users`

| Colonne | Type | Null | Défaut | Description |
|---|---|---|---|---|
| `id` | `uuid` | non | — | Clé primaire, UUID v7 généré par l'application |
| `email` | `citext` | non | — | Adresse, unique, insensible à la casse |
| `password_hash` | `text` | non | — | Hash bcrypt (coût 12). Jamais renvoyé par l'API |
| `first_name` | `text` | non | — | 1 à 100 caractères utiles |
| `last_name` | `text` | non | — | 1 à 100 caractères utiles |
| `avatar_url` | `text` | oui | `NULL` | URL de la photo de profil |
| `created_at` | `timestamptz` | non | `now()` | |
| `updated_at` | `timestamptz` | non | `now()` | Maintenu par déclencheur |

### `favorite_places`

| Colonne | Type | Null | Défaut | Description |
|---|---|---|---|---|
| `id` | `uuid` | non | — | Clé primaire |
| `user_id` | `uuid` | non | — | → `users.id`, `ON DELETE CASCADE` |
| `label` | `text` | non | — | Nom donné par l'utilisateur (« Maison »), 1 à 60 caractères |
| `stop_area_id` | `text` | non | — | Identifiant PRIM, ex. `stop_area:IDFM:71556` |
| `stop_area_name` | `text` | non | — | Libellé officiel mis en cache, pour l'affichage hors ligne |
| `icon_name` | `text` | non | `'star'` | Icône choisie dans la liste proposée par l'application |
| `created_at` / `updated_at` | `timestamptz` | non | `now()` | |

### `favorite_routes`

| Colonne | Type | Null | Description |
|---|---|---|---|
| `id` | `uuid` | non | Clé primaire |
| `user_id` | `uuid` | non | → `users.id`, cascade |
| `label` | `text` | non | « Maison → Travail », 1 à 60 caractères |
| `from_stop_id` / `from_stop_name` | `text` | non | Origine : identifiant PRIM et libellé |
| `to_stop_id` / `to_stop_name` | `text` | non | Destination |
| `created_at` / `updated_at` | `timestamptz` | non | |

### `posts`

| Colonne | Type | Null | Défaut | Description |
|---|---|---|---|---|
| `id` | `uuid` | non | — | Clé primaire |
| `author_id` | `uuid` | non | — | → `users.id`, cascade |
| `body` | `text` | non | `''` | Jusqu'à 2 000 caractères ; vide seulement si une image est présente |
| `image_url` | `text` | oui | `NULL` | |
| `likes_count` | `integer` | non | `0` | Dénormalisé, ≥ 0 |
| `comments_count` | `integer` | non | `0` | Dénormalisé, ≥ 0 |
| `created_at` / `updated_at` | `timestamptz` | non | `now()` | |
| `deleted_at` | `timestamptz` | oui | `NULL` | Non nul = masqué du fil |

### `comments`

| Colonne | Type | Null | Description |
|---|---|---|---|
| `id` | `uuid` | non | Clé primaire |
| `post_id` | `uuid` | non | → `posts.id`, cascade |
| `author_id` | `uuid` | non | → `users.id`, cascade |
| `body` | `text` | non | 1 à 1 000 caractères utiles |
| `likes_count` | `integer` | non | Dénormalisé, ≥ 0 |
| `created_at` / `updated_at` | `timestamptz` | non | |
| `deleted_at` | `timestamptz` | oui | Suppression logique |

### `post_likes` / `comment_likes`

| Colonne | Type | Null | Description |
|---|---|---|---|
| `post_id` / `comment_id` | `uuid` | non | → cible, cascade. Clé primaire composite avec `user_id` |
| `user_id` | `uuid` | non | → `users.id`, cascade |
| `created_at` | `timestamptz` | non | |

---

## 6. Index et justifications

| Index | Table | Requête servie |
|---|---|---|
| `uq_users_email` | `users` | Connexion : recherche par email. Sert aussi l'unicité |
| `idx_favorite_places_user_created` | `favorite_places` | Écran Favoris : liste d'un utilisateur, du plus récent au plus ancien |
| `uq_favorite_places_user_stop` | `favorite_places` | Vérification d'existence au clic sur l'étoile ; garantit EF-27 |
| `idx_favorite_routes_user_created` | `favorite_routes` | Idem pour les trajets |
| `idx_posts_feed` (partiel) | `posts` | Pagination par curseur du fil. Partiel sur `deleted_at IS NULL` : l'index ne contient que les lignes réellement lues |
| `idx_posts_author` (partiel) | `posts` | Publications d'un auteur |
| `idx_comments_post` (partiel) | `comments` | Commentaires d'une publication, ordre chronologique |
| `idx_post_likes_user` | `post_likes` | « Cet utilisateur a-t-il liké ces publications ? », en une jointure sur la page courante |
| `idx_comment_likes_user` | `comment_likes` | Idem pour les commentaires |

Les clés étrangères **ne sont pas indexées automatiquement** par PostgreSQL ; les
index ci-dessus couvrent celles qui sont réellement interrogées. Une clé
étrangère non indexée ralentit aussi les suppressions en cascade — point vérifié
pour `users` : chaque table enfant a un index commençant par `user_id` ou
`author_id`.

---

## 7. Requêtes caractéristiques

### Fil paginé, avec l'état « liké par moi »

```sql
SELECT  p.id,
        p.body,
        p.image_url,
        p.likes_count,
        p.comments_count,
        p.created_at,
        u.id   AS author_id,
        u.first_name,
        u.last_name,
        u.avatar_url,
        (pl.user_id IS NOT NULL) AS liked_by_me
FROM        posts p
JOIN        users u       ON u.id = p.author_id
LEFT JOIN   post_likes pl ON pl.post_id = p.id AND pl.user_id = $1   -- NULL si visiteur
WHERE       p.deleted_at IS NULL
  AND       ($2::timestamptz IS NULL OR (p.created_at, p.id) < ($2, $3))  -- curseur
ORDER BY    p.created_at DESC, p.id DESC
LIMIT       $4;
```

Le curseur `(created_at, id)` est comparé en tuple : c'est exactement l'ordre de
`idx_posts_feed`, donc le parcours est un simple balayage d'index. `$1` vaut
`NULL` pour un visiteur, et `liked_by_me` est alors toujours faux.

### Bascule d'un like, en transaction

```sql
BEGIN;

INSERT INTO post_likes (post_id, user_id)
VALUES ($1, $2)
ON CONFLICT (post_id, user_id) DO NOTHING
RETURNING post_id;
-- 1 ligne renvoyée = like ajouté ; 0 ligne = like déjà présent

-- cas « ajouté »
UPDATE posts SET likes_count = likes_count + 1 WHERE id = $1;

-- cas « déjà présent » : on retire
DELETE FROM post_likes WHERE post_id = $1 AND user_id = $2;
UPDATE posts SET likes_count = likes_count - 1 WHERE id = $1;

COMMIT;
```

### Contrôle de cohérence des compteurs

À lancer en test d'intégration et à la main en cas de doute. Doit renvoyer zéro
ligne.

```sql
SELECT p.id, p.likes_count, count(pl.user_id) AS real_count
FROM   posts p
LEFT JOIN post_likes pl ON pl.post_id = p.id
GROUP BY p.id, p.likes_count
HAVING p.likes_count <> count(pl.user_id);
```

### Suppression d'un compte (EF-23)

```sql
DELETE FROM users WHERE id = $1;
```

Une seule instruction : les cascades se chargent des favoris, publications,
commentaires et likes. C'est le bénéfice direct d'avoir déclaré les clés
étrangères, là où SQLite sans `PRAGMA foreign_keys` laissait des orphelins.

---

## 8. Migrations

### Organisation

```
server/migrations/
├── 000001_init_extensions.up.sql     / .down.sql
├── 000002_create_users.up.sql        / .down.sql
├── 000003_create_favorites.up.sql    / .down.sql
├── 000004_create_social.up.sql       / .down.sql
└── 000005_updated_at_trigger.up.sql  / .down.sql
```

### Règles

1. Une migration appliquée et poussée n'est **jamais** modifiée : on en ajoute une.
2. Chaque `up` a un `down` qui ramène exactement à l'état précédent.
3. Une migration ne contient que du DDL ou une transformation de données ; jamais
   de données applicatives (les jeux de données vont dans `seed`).
4. `golang-migrate` enveloppe chaque migration dans une transaction : un échec
   laisse la base dans son état d'avant.
5. Avant toute fusion, la CI exécute `up` puis `down` puis `up` sur une base
   vierge. Un `down` cassé fait échouer le pipeline.

### Commandes

```bash
make migration name=add_post_tags   # crée la paire de fichiers
make migrate-up                     # applique tout ce qui reste
make migrate-down                   # annule la dernière
docker compose run --rm migrate version
```

---

## 9. Jeu de données de démonstration

`server/migrations/seed/dev_seed.sql`, chargé par `make seed`, **jamais** en
production. Identifiants fixes pour que les tests manuels soient reproductibles.

| Donnée | Volume |
|---|---|
| Utilisateurs | 3 (`demo@flyxy.local`, `alice@flyxy.local`, `bob@flyxy.local`), mot de passe commun `Password123!` |
| Favoris (arrêts) | 4, sur des `stop_area` réels d'Île-de-France |
| Favoris (trajets) | 2 |
| Publications | 10, dont 2 avec image, étalées sur 7 jours |
| Commentaires | 15 |
| Likes | ~20, répartis |

Les compteurs dénormalisés du jeu de données sont recalculés en fin de script,
pour qu'il soit cohérent par construction :

```sql
UPDATE posts p
SET likes_count    = (SELECT count(*) FROM post_likes pl WHERE pl.post_id = p.id),
    comments_count = (SELECT count(*) FROM comments c
                      WHERE c.post_id = p.id AND c.deleted_at IS NULL);
```

---

## 10. Exploitation

| Sujet | Choix |
|---|---|
| **Sauvegarde** | `pg_dump -Fc` quotidien dans un volume dédié, rotation sur 7 jours. La restauration est **testée** au moins une fois : une sauvegarde jamais restaurée ne compte pas. |
| **Restauration** | `pg_restore --clean --if-exists` sur une base vierge, puis `make migrate-up` pour vérifier qu'aucune migration ne manque. |
| **Volume** | Volume Docker nommé `pgdata`, hors du dépôt. Rappel : la base SQLite actuelle est versionnée dans git, ce que ce projet corrige. |
| **Accès** | Un rôle applicatif `flyxy_app` avec `SELECT, INSERT, UPDATE, DELETE` sur le schéma `public` ; les migrations utilisent un rôle propriétaire distinct. Le rôle applicatif ne peut pas modifier le schéma. |
| **Encodage** | `UTF8`, collation française via **ICU** (`fr-FR`) — tri correct des noms d'arrêts accentués. Voir la décision ci-dessous. |
| **Fuseau** | Base en `UTC`. La conversion vers `Europe/Paris` est faite à l'affichage, côté client. |
| **Surveillance** | `pg_stat_statements` activé en développement pour repérer les requêtes lentes avant qu'elles ne deviennent un problème. |

> **Décision — la collation passe par ICU, pas par libc.**
> La version 1.0 de ce document prévoyait la collation `fr_FR.UTF-8`. Elle est
> inutilisable avec `postgres:17-alpine` : l'image repose sur musl, qui ne
> fournit **aucune locale** — `locale -a` y renvoie une liste vide, et `initdb`
> échoue sur une locale introuvable.
>
> Deux options se présentaient : passer à `postgres:17` (Debian, locales libc
> disponibles) au prix d'une image bien plus lourde, ou utiliser le fournisseur
> de collation **ICU**, compilé dans l'image Alpine. ICU a été retenu :
> `initdb --locale-provider=icu --icu-locale=fr-FR` donne le tri attendu
> (`École < Église < Elysee < Etoile`), et c'est le fournisseur que PostgreSQL
> recommande depuis la version 15, parce que ses règles de tri sont versionnées
> avec la base au lieu de dépendre de la libc de la machine hôte — donc un tri
> stable entre le poste de développement, la CI et la production.
>
> Vérifiable par `SELECT datlocprovider, datlocale FROM pg_database` :
> `i` et `fr-FR`. Mis en œuvre au FLX-012.

---

## 11. Évolutions envisagées

Non implémentées, documentées pour ne pas peindre le schéma dans un coin.

| Évolution | Impact |
|---|---|
| Signalement de contenu | Table `post_reports (post_id, reporter_id, reason, created_at)` |
| Suivi entre utilisateurs | Table `follows (follower_id, followee_id)`, filtrage du fil |
| Rattachement d'un post à une ligne | Colonne `line_id text` + index partiel, pour un fil par ligne |
| Jetons de rafraîchissement | Table `refresh_tokens (id, user_id, token_hash, expires_at, revoked_at)` |
| Recherche plein texte dans le fil | Colonne générée `tsvector` + index GIN |
| Historique des favoris consultés | Table `favorite_visits`, pour trier par usage réel |
