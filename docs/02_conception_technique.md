# Document de conception technique — Flyxy Training

> Version 1.0 — 8 décembre 2026
> Référence : [Cahier des charges](01_cahier_des_charges.md)

---

## 1. Vue d'ensemble

### 1.1 Composants

```mermaid
flowchart TB
    subgraph Client["Client mobile — Flutter / MVVM"]
        V["Views<br/>widgets, écrans"]
        VM["ViewModels<br/>ChangeNotifier"]
        REPO["Repositories<br/>cache mémoire, mapping"]
        DS["DataSources<br/>Dio, géolocalisation"]
        V <--> VM
        VM --> REPO
        REPO --> DS
    end

    subgraph Serveur["API Go — architecture hexagonale"]
        direction TB
        AIN["Adapters entrants<br/>REST (Gin)"]
        APP["Application<br/>cas d'usage"]
        DOM["Domaine<br/>entités, règles"]
        AOUT["Adapters sortants<br/>PostgreSQL · PRIM · sécurité · médias"]
        AIN --> APP
        APP --> DOM
        APP --> AOUT
    end

    subgraph Infra["Infrastructure — Docker"]
        PG[("PostgreSQL 17")]
        MIG["Migrations<br/>golang-migrate"]
    end

    subgraph Externe["Services externes"]
        PRIM[["API PRIM / Navitia"]]
        MEDIA[["Stockage de médias"]]
        LLM[["Service IA"]]
    end

    DS -->|"HTTPS / JSON"| AIN
    AOUT -->|"SQL / pgx"| PG
    MIG --> PG
    AOUT -->|"HTTPS"| PRIM
    AOUT -->|"HTTPS"| MEDIA
    AOUT -->|"HTTPS"| LLM
```

### 1.2 Principes directeurs

| Principe | Conséquence concrète |
|---|---|
| **La dépendance pointe vers l'intérieur** | `domain` ne connaît personne ; `application` ne connaît que `domain` ; les adapters connaissent `application` et `domain`, jamais l'inverse. |
| **Le domaine est pur** | Aucun import hors bibliothèque standard. Ni `gin`, ni `pgx`, ni `json`, ni horloge système directe. |
| **Le temps est injecté** | Toute logique dépendant de l'heure reçoit une fonction `now func() time.Time`, substituable en test. |
| **Les erreurs sont du domaine** | Le domaine déclare des erreurs sentinelles ; les adapters traduisent (code HTTP, code SQL) mais n'en inventent pas. |
| **Un port par besoin, pas par technologie** | `StationProvider`, pas `NavitiaClient`. Le nom décrit ce dont l'application a besoin. |
| **Pas d'abstraction spéculative** | Un port n'existe que s'il a au moins deux implémentations réelles, dont celles de test. |

> **Décision — hexagonal plutôt que couches.**
> L'API actuelle est en couches `handlers → services → repositories`. Elle
> fonctionne, mais les services importent GORM et les modèles portent des tags
> `gorm:`, donc la logique métier est liée à la base. L'hexagonal déplace cette
> frontière : la règle « on ne garde que les départs à moins de 45 minutes » doit
> être testable sans base, sans réseau et sans serveur HTTP. C'est le cœur de
> l'exercice.

---

## 2. Arborescence du dépôt

```
flyxy_training/
├── docs/                             # ce dossier
├── server/
│   ├── cmd/
│   │   └── api/
│   │       └── main.go               # composition root : seul endroit qui câble tout
│   ├── internal/
│   │   ├── domain/                   # ❶ cœur — zéro dépendance externe
│   │   │   ├── transport/
│   │   │   │   ├── station.go
│   │   │   │   ├── departure.go
│   │   │   │   ├── location.go
│   │   │   │   ├── transport_mode.go
│   │   │   │   ├── departure_status.go
│   │   │   │   └── filter.go
│   │   │   ├── account/
│   │   │   │   ├── user.go
│   │   │   │   ├── email.go
│   │   │   │   ├── password.go       # règles de robustesse, pas le hachage
│   │   │   │   └── favorite.go
│   │   │   ├── social/
│   │   │   │   ├── post.go
│   │   │   │   ├── comment.go
│   │   │   │   └── like.go
│   │   │   └── errors.go             # erreurs sentinelles partagées
│   │   ├── application/              # ❷ orchestration
│   │   │   ├── ports/
│   │   │   │   ├── in/               # ce que l'application sait faire
│   │   │   │   │   ├── transport.go
│   │   │   │   │   ├── account.go
│   │   │   │   │   ├── favorite.go
│   │   │   │   │   └── social.go
│   │   │   │   └── out/              # ce dont l'application a besoin
│   │   │   │       ├── station_provider.go
│   │   │   │       ├── user_repository.go
│   │   │   │       ├── favorite_repository.go
│   │   │   │       ├── post_repository.go
│   │   │   │       ├── password_hasher.go
│   │   │   │       ├── token_issuer.go
│   │   │   │       ├── media_store.go
│   │   │   │       └── transaction.go
│   │   │   └── service/              # implémentations des ports d'entrée
│   │   │       ├── get_stations.go
│   │   │       ├── search_places.go
│   │   │       ├── plan_journey.go
│   │   │       ├── register_user.go
│   │   │       ├── authenticate_user.go
│   │   │       ├── manage_profile.go
│   │   │       ├── manage_favorites.go
│   │   │       └── manage_feed.go
│   │   ├── adapter/                  # ❸ périphérie
│   │   │   ├── in/
│   │   │   │   └── rest/
│   │   │   │       ├── router.go
│   │   │   │       ├── middleware/   # auth, CORS, logs, recovery, request-id
│   │   │   │       ├── handler/      # un fichier par ressource
│   │   │   │       └── dto/          # structures JSON + mapping domaine ↔ JSON
│   │   │   └── out/
│   │   │       ├── postgres/
│   │   │       │   ├── pool.go
│   │   │       │   ├── user_repository.go
│   │   │       │   ├── favorite_repository.go
│   │   │       │   ├── post_repository.go
│   │   │       │   ├── transaction.go
│   │   │       │   └── mapping.go
│   │   │       ├── prim/             # client HTTP PRIM
│   │   │       ├── navitia/          # modèle de données + parsing Navitia
│   │   │       ├── memory/           # implémentations en mémoire, pour les tests
│   │   │       ├── security/         # bcrypt, JWT
│   │   │       └── media/            # stockage d'images
│   │   ├── config/
│   │   │   └── config.go             # lecture et validation de l'environnement
│   │   └── platform/
│   │       ├── logging/              # logger structuré (log/slog)
│   │       └── httpx/                # client HTTP partagé, timeouts, retry
│   ├── migrations/                   # 000001_xxx.up.sql / .down.sql
│   ├── test/
│   │   ├── integration/              # tests sur PostgreSQL réel
│   │   ├── fixtures/                 # réponses PRIM enregistrées
│   │   └── architecture_test.go      # vérifie les règles de dépendance
│   ├── Dockerfile
│   ├── .env.example
│   ├── go.mod
│   └── Makefile
├── client_mobile/                    # application Flutter (MVVM)
├── docker-compose.yml
├── docker-compose.ci.yml
└── .github/workflows/
    ├── ci.yml
    └── cd.yml
```

> **Décision — un sous-dossier de domaine par contexte** (`transport`,
> `account`, `social`).
> L'actuel `refonte_api` met tout dans un seul package `domain`. À l'échelle de
> Flyxy, trois contextes émergent clairement et n'ont presque rien en commun :
> les séparer évite un package fourre-tout et rend visibles les dépendances
> entre contextes (il ne doit pas y en avoir, hors identifiants).

---

## 3. Le domaine

### 3.1 Contexte *transport*

Reprend et complète ce qui existe dans `flyxy_refonte_api/internal/domain`.

```mermaid
classDiagram
    class Location {
        +float64 Latitude
        +float64 Longitude
        +NewLocation(lat, lon) Location
        +DistanceTo(other) float64
    }
    class Station {
        +string ID
        +string Name
        +Location Location
        +List~Departure~ Departures
    }
    class Departure {
        +string ID
        +TransportMode Mode
        +string LineCode
        +string LineColor
        +string Direction
        +string Platform
        +Time ScheduledTime
        +Time ExpectedTime
        +DepartureStatus Status
        +WaitingTime(now) int
        +Delay() int
        +IsUsable() bool
    }
    class TransportMode {
        <<enumeration>>
        metro bus tramway rer train unknown
    }
    class DepartureStatus {
        <<enumeration>>
        on_time delayed cancelled modified no_data
    }
    Station "1" o-- "*" Departure
    Station --> Location
    Departure --> TransportMode
    Departure --> DepartureStatus
```

Règles portées par le domaine, et donc testables sans aucune infrastructure :

| Règle | Emplacement |
|---|---|
| Une latitude est dans [-90, 90], une longitude dans [-180, 180] ; sinon `ErrInvalidLocation`. | `Location.NewLocation` |
| La distance entre deux points est calculée par la formule de haversine. | `Location.DistanceTo` |
| Le temps d'attente est l'écart en minutes entre l'heure réelle attendue et maintenant, arrondi, jamais négatif. | `Departure.WaitingTime` |
| Le retard est l'écart entre heure réelle et heure théorique, jamais négatif. | `Departure.Delay` |
| Un départ sans heure réelle est inexploitable et doit être écarté. | `Departure.IsUsable` |
| On ne garde que les départs à moins de 45 minutes, triés par heure, limités à 4 par arrêt. | `filter.UpcomingDepartures` |
| Les arrêts sont triés par distance croissante à la position de l'utilisateur, limités à 5. | `Station.SortByDistance` |

> **Décision — le filtrage des départs reste dans le domaine, pas en SQL.**
> Les horaires ne sont jamais persistés : ils viennent de PRIM à chaque requête.
> La règle métier ne peut donc pas être déléguée à la base. C'est aussi ce qui
> rend le domaine réellement testable : ces règles sont de l'arithmétique sur des
> structures en mémoire.

### 3.2 Contexte *account*

| Entité | Invariants portés par le domaine |
|---|---|
| `User` | Email valide et normalisé en minuscules ; prénom et nom non vides ; identité stable (UUID). |
| `Password` | Au moins 8 caractères. Le domaine valide la robustesse ; il ne hache pas (le hachage est un port de sortie). |
| `FavoritePlace` | Appartient à un utilisateur ; nom non vide ; `stop_area_id` non vide. |
| `FavoriteRoute` | Départ et arrivée différents et non vides. |

> **Décision — le hachage est un port, pas une méthode du domaine.**
> `bcrypt` est une bibliothèque externe : l'importer dans `domain` violerait
> ENF-12. Le domaine manipule un `PasswordHash` opaque (`type PasswordHash
> string`) ; `out.PasswordHasher` sait le produire et le vérifier. Changer de
> fonction de hachage (argon2id) ne toucherait que l'adapter.

### 3.3 Contexte *social*

| Entité | Invariants |
|---|---|
| `Post` | Texte ou image obligatoire (l'un des deux au moins) ; texte limité à 2 000 caractères ; auteur connu. |
| `Comment` | Texte non vide, limité à 1 000 caractères ; rattaché à une publication existante. |
| `Like` | Un utilisateur ne peut liker un même objet qu'une fois — invariant exprimé dans le domaine **et** garanti par une contrainte d'unicité en base. |

> **Décision — unicité du like vérifiée deux fois.**
> Le domaine exprime la règle, la base la garantit sous concurrence. Le service
> tente l'insertion et traduit la violation de contrainte unique en « like déjà
> présent » plutôt que de lire puis écrire : c'est correct sous concurrence, et
> c'est une occasion d'apprendre à mapper un code d'erreur PostgreSQL (`23505`)
> vers une erreur du domaine.

---

## 4. Ports

### 4.1 Ports d'entrée (`application/ports/in`)

Un port d'entrée = un cas d'usage. Signatures indicatives :

```go
package in

type GetNearbyStations interface {
    Execute(ctx context.Context, loc transport.Location, radiusMeters int) ([]transport.Station, error)
}

type SearchPlaces interface {
    Execute(ctx context.Context, query string) ([]transport.Place, error)
}

type PlanJourney interface {
    Execute(ctx context.Context, from, to transport.PlaceRef, departAt time.Time) ([]transport.Journey, error)
}

type RegisterUser interface {
    Execute(ctx context.Context, cmd RegisterUserCommand) (account.User, error)
}

type AuthenticateUser interface {
    Execute(ctx context.Context, email, password string) (account.User, Token, error)
}

type ManageFavorites interface {
    AddPlace(ctx context.Context, userID account.UserID, cmd AddFavoritePlaceCommand) (account.FavoritePlace, error)
    ListPlaces(ctx context.Context, userID account.UserID) ([]account.FavoritePlace, error)
    RemovePlace(ctx context.Context, userID account.UserID, id account.FavoriteID) error
    // … idem pour les trajets
}

type ManageFeed interface {
    Publish(ctx context.Context, userID account.UserID, cmd PublishPostCommand) (social.Post, error)
    List(ctx context.Context, viewer *account.UserID, page Pagination) (social.PostPage, error)
    ToggleLike(ctx context.Context, userID account.UserID, postID social.PostID) (bool, error)
    // …
}
```

Les paramètres d'entrée complexes passent par des structures `…Command`, pas par
des listes d'arguments qui s'allongent. Les sorties sont des entités du domaine,
jamais des DTO JSON : le mapping vers JSON est la responsabilité de l'adapter
REST.

### 4.2 Ports de sortie (`application/ports/out`)

```go
package out

type StationProvider interface {
    NearbyStations(ctx context.Context, loc transport.Location, radiusMeters int) ([]transport.Station, error)
    StationByID(ctx context.Context, id transport.StationID) (*transport.Station, error)
    SearchPlaces(ctx context.Context, query string) ([]transport.Place, error)
    Journeys(ctx context.Context, from, to transport.PlaceRef, at time.Time) ([]transport.Journey, error)
    Disruptions(ctx context.Context, loc transport.Location) ([]transport.Disruption, error)
}

type UserRepository interface {
    Create(ctx context.Context, u account.User) error
    ByID(ctx context.Context, id account.UserID) (*account.User, error)
    ByEmail(ctx context.Context, email account.Email) (*account.User, error)
    Update(ctx context.Context, u account.User) error
    Delete(ctx context.Context, id account.UserID) error
}

type PasswordHasher interface {
    Hash(plain string) (account.PasswordHash, error)
    Verify(hash account.PasswordHash, plain string) bool
}

type TokenIssuer interface {
    Issue(userID account.UserID, ttl time.Duration) (string, error)
    Parse(token string) (account.UserID, error)
}

type TxManager interface {
    WithinTx(ctx context.Context, fn func(ctx context.Context) error) error
}
```

> **Décision — la transaction est un port.**
> Publier un commentaire incrémente un compteur sur la publication : deux
> écritures, une seule transaction. Plutôt que de faire fuiter `pgx.Tx` dans les
> services, `TxManager` expose `WithinTx` et place la transaction dans le
> `context`. Les repositories PostgreSQL y lisent la transaction courante si elle
> existe, et retombent sinon sur le pool. Les services restent ignorants de la
> technologie, et une implémentation en mémoire (`fn(ctx)` exécuté directement)
> suffit en test.

---

## 5. Adapters

### 5.1 Adapter entrant REST

Un handler ne fait que quatre choses, dans cet ordre :

1. Extraire et valider les paramètres (query, path, corps JSON).
2. Appeler **un** port d'entrée.
3. Traduire l'erreur éventuelle en code HTTP.
4. Mapper le résultat vers un DTO et le sérialiser.

Aucune règle métier dans un handler. Aucun accès à la base dans un handler.

**Traduction des erreurs** — table unique, dans `rest/errors.go` :

| Erreur du domaine | HTTP | Code applicatif |
|---|---|---|
| `ErrInvalidLocation`, `ErrInvalidRadius`, `ErrValidation` | 400 | `invalid_request` |
| `ErrUnauthenticated` | 401 | `unauthenticated` |
| `ErrForbidden` | 403 | `forbidden` |
| `ErrStationNotFound`, `ErrDepartureNotFound`, `ErrNotFound` | 404 | `not_found` |
| `ErrAlreadyExists` (email pris, favori en double) | 409 | `conflict` |
| `ErrRateLimited` | 429 | `rate_limited` |
| `ErrUpstreamUnauthorized`, `ErrInvalidPayload` | 502 | `upstream_error` |
| `ErrUpstreamUnavailable` | 503 | `upstream_unavailable` |
| tout le reste | 500 | `internal_error` |

Format d'erreur uniforme :

```json
{ "error": { "code": "invalid_request", "message": "latitude hors bornes", "request_id": "01JF…" } }
```

**Middlewares**, dans l'ordre de la chaîne :

`RequestID` → `StructuredLogger` → `Recovery` → `CORS` → `RateLimit` → `Auth`
(sur les groupes protégés).

### 5.2 Contrat d'API

Préfixe : `/api/v1`.

| Méthode | Chemin | Auth | Description |
|---|---|---|---|
| `GET` | `/healthz` | — | Vivacité du processus |
| `GET` | `/readyz` | — | Base joignable, dépendances prêtes |
| `GET` | `/stations/nearby?lat&lon&radius` | — | Arrêts et prochains départs autour d'un point |
| `GET` | `/stations/{id}/departures` | — | Départs d'un arrêt précis |
| `GET` | `/places?q=` | — | Autocomplétion d'arrêts et d'adresses |
| `GET` | `/journeys?from&to&datetime` | — | Calcul d'itinéraire |
| `GET` | `/vehicle-journeys/{id}` | — | Arrêts desservis par une course |
| `GET` | `/disruptions?lat&lon` | — | Perturbations à proximité |
| `POST` | `/auth/register` | — | Création de compte |
| `POST` | `/auth/login` | — | Connexion, pose le cookie de session |
| `POST` | `/auth/logout` | cookie | Déconnexion, efface le cookie |
| `GET` | `/me` | cookie | Profil courant |
| `PATCH` | `/me` | cookie | Modification du profil |
| `POST` | `/me/avatar` | cookie | Envoi d'une photo de profil |
| `DELETE` | `/me` | cookie | Suppression du compte |
| `GET`/`POST` | `/me/favorites/places` | cookie | Lister / ajouter un arrêt favori |
| `DELETE` | `/me/favorites/places/{id}` | cookie | Retirer un arrêt favori |
| `GET`/`POST` | `/me/favorites/routes` | cookie | Lister / ajouter un trajet favori |
| `DELETE` | `/me/favorites/routes/{id}` | cookie | Retirer un trajet favori |
| `GET` | `/posts?cursor&limit` | optionnelle | Fil, paginé par curseur |
| `POST` | `/posts` | cookie | Publier |
| `PATCH`/`DELETE` | `/posts/{id}` | cookie | Modifier / supprimer sa publication |
| `POST` | `/posts/{id}/like` | cookie | Basculer le like |
| `GET`/`POST` | `/posts/{id}/comments` | optionnelle / cookie | Lister / ajouter un commentaire |
| `POST` | `/comments/{id}/like` | cookie | Basculer le like d'un commentaire |
| `POST` | `/chat` | optionnelle | Question à l'assistant |

**Réponse type — `GET /api/v1/stations/nearby?lat=48.8566&lon=2.3522&radius=500`**

```json
{
  "data": [
    {
      "station": {
        "id": "stop_area:IDFM:71556",
        "name": "Châtelet - Les Halles",
        "lat": 48.8619,
        "lon": 2.3465,
        "distance_meters": 180
      },
      "departures": [
        {
          "id": "vehicle_journey:IDFM:12345",
          "transport_mode": "rer",
          "line_code": "A",
          "line_color": "E3051C",
          "line_text_color": "FFFFFF",
          "direction": "Marne-la-Vallée - Chessy",
          "platform": "Voie 2",
          "scheduled_time": "2026-12-08T17:13:00+01:00",
          "expected_time": "2026-12-08T17:15:00+01:00",
          "waiting_minutes": 5,
          "delay_minutes": 2,
          "status": "delayed"
        }
      ]
    }
  ],
  "meta": { "generated_at": "2026-12-08T17:10:00+01:00", "source": "PRIM / Île-de-France Mobilités" }
}
```

> **Décision — `expected_time` absolu *et* `waiting_minutes`.**
> Le client recalcule les minutes à chaque image à partir de l'horodatage absolu
> et ignore `waiting_minutes`. Ce champ n'est conservé que pour la lisibilité des
> réponses pendant le développement et pour d'éventuels clients anciens. Le bug
> à éviter est connu, et documenté dans l'application actuelle : un libellé figé
> côté serveur vieillit entre deux rafraîchissements et affiche « 6 min » quand
> le bus est à quai.

> **Décision — pagination par curseur pour le fil.**
> `?cursor=<created_at|id>&limit=20` plutôt que `offset`. Sur un flux où l'on
> insère en tête, `offset` fait réapparaître ou disparaître des éléments entre
> deux pages. Le curseur est stable et s'indexe bien (`(created_at DESC, id DESC)`).

### 5.3 Adapter sortant PostgreSQL

- Pilote **`pgx/v5`** en mode pool (`pgxpool`), sans `database/sql`.
- Une requête par méthode, SQL lisible en constante nommée, **toujours paramétrée**.
- Le mapping ligne → entité du domaine est explicite, dans `mapping.go`.
- Traduction des erreurs PostgreSQL :

| Code | Signification | Erreur du domaine |
|---|---|---|
| `23505` | violation d'unicité | `ErrAlreadyExists` |
| `23503` | violation de clé étrangère | `ErrNotFound` ou `ErrValidation` selon le contexte |
| `pgx.ErrNoRows` | aucune ligne | `ErrNotFound` |
| `context.DeadlineExceeded` | timeout | `ErrUnavailable` |

Paramètres du pool : `max_conns=10`, `min_conns=2`, `max_conn_lifetime=30m`,
`health_check_period=1m`. Ces valeurs sont lues depuis l'environnement.

### 5.4 Adapter sortant PRIM

Reprend le client existant de `flyxy_refonte_api/internal/adapter/out/prim`, qui
est déjà correct dans son principe, et l'étend.

- Base : `https://prim.iledefrance-mobilites.fr/marketplace/v2/navitia`
- En-tête `apikey`, clé lue dans l'environnement, jamais journalisée.
- Timeout 10 s, `context` propagé.
- Traduction des statuts HTTP vers les erreurs du domaine (401/403 → upstream
  non autorisé, 404 → arrêt introuvable, 429 → quota, ≥ 500 → indisponible).
- Le parsing Navitia vit dans un package séparé (`out/navitia`) : structures
  JSON brutes d'un côté, conversion vers le domaine de l'autre.

**Problème identifié dans l'existant, à corriger** : `NearbyStations` appelle
`places_nearby` puis boucle **séquentiellement** sur chaque arrêt pour obtenir
ses départs. Avec 8 arrêts à 300 ms, cela fait 2,4 s. Correction prévue :
appels concurrents bornés (`errgroup` avec `SetLimit(4)`), résultats réassemblés
dans l'ordre d'origine. Les erreurs partielles (un arrêt indisponible) sont
ignorées, comme aujourd'hui, mais comptabilisées dans les logs.

**Cache** : les réponses de `places_nearby` sont stables dans le temps
(géographie, pas horaires). Elles sont mises en cache en mémoire 10 minutes,
clés arrondies à ~50 m. Les départs, eux, ne sont **jamais** mis en cache.

> **Décision — un adapter de fixtures.**
> `out/prim/fixtures` implémente `StationProvider` en relisant des réponses PRIM
> réelles enregistrées dans `test/fixtures/`. Activé par `PRIM_MODE=fixtures`,
> il permet de développer sans réseau ni quota, et sert de base aux tests
> d'intégration HTTP. C'est aussi la preuve que le port est bien un port : deux
> implémentations réelles existent.

### 5.5 Adapters sortants de sécurité et de médias

| Adapter | Implémentation | Port |
|---|---|---|
| `security.BcryptHasher` | `golang.org/x/crypto/bcrypt`, coût 12 | `PasswordHasher` |
| `security.JWTIssuer` | HS256, secret ≥ 32 octets, TTL 24 h, claims `sub`, `iat`, `exp` | `TokenIssuer` |
| `media.LocalStore` | Écriture sur volume Docker, sert `/media/*` — mode développement | `MediaStore` |
| `media.CloudinaryStore` | Service externe — mode production | `MediaStore` |

Le jeton est posé en cookie `HttpOnly`, `Secure` (hors développement local),
`SameSite=Lax`, `Path=/`, `Max-Age=86400`. Le client mobile le gère déjà via
`dio_cookie_manager` + `PersistCookieJar` : rien à changer côté mobile.

---

## 6. Flux détaillés

### 6.1 Départs à proximité

```mermaid
sequenceDiagram
    autonumber
    participant VM as TransportViewModel
    participant H as StationsHandler
    participant UC as GetNearbyStations
    participant D as domain/transport
    participant P as prim.Client
    participant X as API PRIM

    VM->>H: GET /stations/nearby?lat&lon&radius
    H->>H: parse + valide les paramètres
    H->>UC: Execute(ctx, Location, 500)
    UC->>UC: rayon vide → 500 ; > 2000 → ErrInvalidRadius
    UC->>P: NearbyStations(ctx, loc, 500)
    P->>X: GET /coord/{lon;lat}/places_nearby
    X-->>P: liste de stop_area
    par pour chaque arrêt, 4 en parallèle
        P->>X: GET /stop_areas/{id}/departures?data_freshness=realtime
        X-->>P: départs bruts
    end
    P->>P: parsing Navitia → entités du domaine
    P-->>UC: []Station
    UC->>D: SortByDistance(stations, loc)
    UC->>D: UpcomingDepartures(45 min, 4 max) par arrêt
    UC->>UC: écarte les arrêts sans départ ; garde les 5 premiers
    UC-->>H: []Station
    H->>H: mapping DTO
    H-->>VM: 200 { data: [...] }
```

Cas d'erreur : aucun arrêt → `ErrStationNotFound` → 404. Arrêts trouvés mais
aucun départ exploitable → `ErrDepartureNotFound` → 404. PRIM en panne →
`ErrUpstreamUnavailable` → 503, et le ViewModel conserve les données précédentes
en affichant un bandeau discret plutôt qu'un écran vide.

### 6.2 Inscription

```mermaid
sequenceDiagram
    autonumber
    participant C as Client
    participant H as AuthHandler
    participant UC as RegisterUser
    participant A as domain/account
    participant HA as BcryptHasher
    participant R as postgres.UserRepository
    participant DB as PostgreSQL

    C->>H: POST /auth/register {first_name, last_name, email, password}
    H->>UC: Execute(ctx, RegisterUserCommand)
    UC->>A: NewEmail(raw) → normalisation + validation
    UC->>A: ValidatePassword(plain) → ≥ 8 caractères
    UC->>HA: Hash(plain)
    HA-->>UC: PasswordHash
    UC->>A: NewUser(id, email, nom, prénom, hash)
    UC->>R: Create(ctx, user)
    R->>DB: INSERT INTO users (…) VALUES ($1,…)
    alt violation d'unicité (23505)
        DB-->>R: erreur 23505
        R-->>UC: ErrAlreadyExists
        UC-->>H: ErrAlreadyExists
        H-->>C: 409 { error: { code: "conflict" } }
    else succès
        DB-->>R: ok
        R-->>UC: nil
        UC-->>H: User
        H-->>C: 201 { data: { id, email, first_name, last_name } }
    end
```

Le hash n'apparaît ni dans la réponse, ni dans les logs : le DTO de sortie ne
contient simplement pas le champ, et `User.String()` le masque.

### 6.3 Like d'une publication

```mermaid
sequenceDiagram
    participant H as PostHandler
    participant UC as ManageFeed
    participant TX as TxManager
    participant R as postgres.PostRepository
    participant DB as PostgreSQL

    H->>UC: ToggleLike(ctx, userID, postID)
    UC->>TX: WithinTx(ctx, fn)
    TX->>DB: BEGIN
    UC->>R: InsertLike(ctx, postID, userID)
    alt 23505 — like déjà présent
        R-->>UC: ErrAlreadyExists
        UC->>R: DeleteLike(ctx, postID, userID)
        R->>DB: DELETE … ; UPDATE posts SET likes_count = likes_count - 1
        UC-->>H: liked = false
    else insertion réussie
        R->>DB: UPDATE posts SET likes_count = likes_count + 1
        UC-->>H: liked = true
    end
    TX->>DB: COMMIT
    H-->>H: 200 { data: { liked, likes_count } }
```

---

## 7. Configuration

Toute la configuration vient de l'environnement, lue et **validée au démarrage**
dans `internal/config`. Un démarrage avec une configuration incomplète échoue
immédiatement avec un message explicite — jamais un `panic` tardif en pleine
requête.

| Variable | Obligatoire | Défaut | Rôle |
|---|---|---|---|
| `APP_ENV` | non | `development` | `development` \| `test` \| `production` |
| `HTTP_PORT` | non | `8080` | Port d'écoute |
| `HTTP_READ_TIMEOUT` | non | `10s` | |
| `HTTP_WRITE_TIMEOUT` | non | `15s` | |
| `DATABASE_URL` | **oui** | — | `postgres://user:pass@host:5432/flyxy?sslmode=disable` |
| `DATABASE_MAX_CONNS` | non | `10` | |
| `PRIM_API_KEY` | oui si `PRIM_MODE=live` | — | Clé PRIM |
| `PRIM_BASE_URL` | non | URL PRIM v2 | Surchargeable pour les tests |
| `PRIM_MODE` | non | `live` | `live` \| `fixtures` |
| `JWT_SECRET` | **oui** | — | ≥ 32 octets ; le démarrage échoue sinon |
| `JWT_TTL` | non | `24h` | |
| `BCRYPT_COST` | non | `12` | |
| `ALLOWED_ORIGINS` | non | `http://localhost:5173` | Liste séparée par des virgules |
| `MEDIA_DRIVER` | non | `local` | `local` \| `cloudinary` |
| `LOG_LEVEL` | non | `info` | `debug` \| `info` \| `warn` \| `error` |

`server/.env.example` liste toutes ces variables avec des valeurs de
développement. `.env` est dans `.gitignore`.

> **Note sur l'existant.** Le dépôt Flyxy actuel contient des fichiers `.env`
> versionnés avec de vraies clés (PRIM, JWT, Cloudinary, IA, STIB). Ces clés
> doivent être considérées comme compromises et **régénérées** avant toute
> réutilisation ici, et les `.env` retirés de l'historique. Aucune de ces valeurs
> n'est reprise dans ce projet.

---

## 8. Docker

### 8.1 Image de l'API

`server/Dockerfile`, multi-stage :

```dockerfile
# --- étape de build ---
FROM golang:1.27-alpine AS builder
WORKDIR /src
COPY go.mod go.sum ./
RUN go mod download                      # couche mise en cache tant que go.mod ne bouge pas
COPY . .
RUN CGO_ENABLED=0 go build -trimpath -ldflags="-s -w" -o /out/api ./cmd/api

# --- image finale ---
FROM gcr.io/distroless/static-debian12:nonroot
COPY --from=builder /out/api /api
COPY --from=builder /src/migrations /migrations
USER nonroot:nonroot
EXPOSE 8080
ENTRYPOINT ["/api"]
```

Points d'apprentissage visés : ordre des couches et cache, `CGO_ENABLED=0` pour
un binaire statique, image finale sans shell ni gestionnaire de paquets,
exécution non-root. Image attendue : moins de 25 Mo.

### 8.2 Composition de développement

`docker-compose.yml` à la racine :

| Service | Image | Rôle |
|---|---|---|
| `db` | `postgres:17-alpine` | Base. Volume nommé `pgdata`. Healthcheck `pg_isready`. |
| `migrate` | `migrate/migrate` | Applique les migrations au démarrage, puis s'arrête. `depends_on: db (service_healthy)`. |
| `api` | build local de `server/` | L'API. `depends_on: migrate (service_completed_successfully)`. |
| `adminer` | `adminer` | Interface SQL sur `localhost:8081`. Profil `tools`. |

En développement, le service `api` monte le code source et tourne derrière
`air` (rechargement à chaud) via un `Dockerfile.dev` distinct ; l'image
distroless reste celle de production.

> **Décision — les migrations sont un service, pas une étape du démarrage de l'API.**
> Si l'API appliquait elle-même les migrations, deux instances démarrant
> simultanément entreraient en conflit, et un échec de migration deviendrait un
> échec de démarrage difficile à diagnostiquer. Un service dédié rend l'étape
> visible, rejouable seule (`docker compose run --rm migrate up`), et prépare le
> terrain pour un déploiement où la migration est un job distinct.

### 8.3 Commandes

Un `Makefile` sert de surcouche mémorisable :

| Commande | Effet |
|---|---|
| `make up` | Démarre la composition complète |
| `make down` | Arrête, conserve les volumes |
| `make reset` | Arrête et **supprime** le volume de base |
| `make migrate-up` / `make migrate-down` | Applique / annule une migration |
| `make migration name=add_x` | Crée une paire de fichiers de migration |
| `make seed` | Charge le jeu de données de démonstration |
| `make test` | Tests unitaires |
| `make test-integration` | Tests d'intégration, base éphémère |
| `make lint` | `golangci-lint run` |
| `make psql` | Ouvre un shell SQL dans le conteneur |

---

## 9. CI/CD

### 9.1 Intégration continue — `.github/workflows/ci.yml`

Déclenchement : chaque `push` et chaque `pull_request`.

```mermaid
flowchart LR
    A[push / PR] --> B[Setup Go + cache]
    B --> C[go vet + golangci-lint]
    B --> D[Tests unitaires<br/>domain + application]
    C --> E[Tests d'intégration<br/>service PostgreSQL]
    D --> E
    E --> F[Test d'architecture]
    F --> G[Build image<br/>sans publication]
    A --> H[dart analyze + flutter test]
    G --> I{Tout vert ?}
    H --> I
    I -->|oui| J[Fusion autorisée]
    I -->|non| K[Fusion bloquée]
```

| Étape | Outil | Bloquante |
|---|---|---|
| Format | `gofmt -l` (sortie non vide = échec) | oui |
| Analyse statique | `go vet`, `golangci-lint` | oui |
| Tests unitaires | `go test ./internal/domain/... ./internal/application/... -race -cover` | oui |
| Seuil de couverture | ≥ 70 % sur ces deux arbres (ENF-10) | oui |
| Tests d'intégration | `go test ./test/integration/...` avec un `services: postgres` GitHub Actions | oui |
| Test d'architecture | vérifie qu'aucun fichier de `internal/domain` n'importe hors stdlib | oui |
| Secrets | `gitleaks` | oui |
| Build image | `docker build`, sans `push` | oui |
| Mobile | `dart analyze`, `flutter test` | oui |

> **Décision — service PostgreSQL de GitHub Actions plutôt que testcontainers.**
> Pour un projet d'une personne, `services: postgres:17` est immédiat, sans
> dépendance supplémentaire, et correspond à ce qui tourne en local via Compose.
> Testcontainers reste une piste d'amélioration une fois le pipeline stabilisé —
> son intérêt (base isolée par test) ne se fait sentir qu'avec une suite plus
> grosse.

### 9.2 Déploiement continu — `.github/workflows/cd.yml`

Déclenchement : fusion dans `main`, après succès de la CI.

1. Build **multi-arch** (`linux/amd64`, `linux/arm64`) via `docker buildx`.
2. Étiquetage : `ghcr.io/<owner>/flyxy-api:<sha>` **et** `:latest`.
3. Publication sur GHCR avec le `GITHUB_TOKEN`.
4. Connexion SSH à la machine cible.
5. `docker compose pull && docker compose run --rm migrate up && docker compose up -d api`.
6. Vérification : attendre que `/readyz` réponde `200` pendant 60 s maximum.
7. En cas d'échec : redéploiement du tag précédent, et le job échoue bruyamment.

> **Décision — déployer une image, pas un `git pull`.**
> Le déploiement actuel de Flyxy fait `git reset --hard` + `go build` **sur le
> serveur**, en sauvegardant au passage la base SQLite qui vit dans le dépôt. Ce
> montage explique l'essentiel de la fragilité : l'artefact déployé n'est jamais
> celui qui a été testé, la machine a besoin d'une chaîne de compilation Go, et
> les données applicatives sont mêlées au code. Déployer une image immuable
> identifiée par le SHA du commit supprime les trois problèmes d'un coup, et
> rend le retour arrière trivial.

### 9.3 Branches

| Branche | Rôle |
|---|---|
| `main` | Toujours déployable. Protégée : CI verte obligatoire, pas de poussée directe. |
| `feature/*`, `fix/*`, `docs/*`, `refactor/*` | Travail en cours, fusion par PR |

Messages de commit en *Conventional Commits*, comme dans Flyxy.

---

## 10. Stratégie de tests

```mermaid
flowchart TB
    subgraph P["Pyramide"]
        direction TB
        E2E["Tests HTTP bout en bout<br/>peu nombreux · adapter PRIM en fixtures · base réelle"]
        INT["Tests d'intégration<br/>repositories contre PostgreSQL · client PRIM contre serveur simulé"]
        UNIT["Tests unitaires<br/>domaine (sans dépendance) · cas d'usage (ports substitués)"]
    end
    UNIT --> INT --> E2E
```

| Niveau | Cible | Doublures | Exemples |
|---|---|---|---|
| **Unitaire — domaine** | `internal/domain/**` | aucune | Bornes de `Location`, haversine, `WaitingTime` à la minute près, filtrage à 45 minutes, tri par distance, validation d'email |
| **Unitaire — application** | `internal/application/service/**` | ports de sortie en mémoire | Rayon par défaut, rayon hors bornes, aucun arrêt → `ErrStationNotFound`, email déjà pris → `ErrAlreadyExists`, bascule du like |
| **Intégration — base** | `adapter/out/postgres/**` | PostgreSQL réel, base éphémère | Unicité de l'email, unicité du favori, cascade de suppression, pagination par curseur, transaction annulée |
| **Intégration — PRIM** | `adapter/out/prim`, `adapter/out/navitia` | `httptest.Server` servant des fixtures | Parsing d'une réponse réelle, 401 → erreur upstream, 429 → quota, JSON malformé → payload invalide, timeout |
| **Bout en bout HTTP** | routeur complet | PRIM en fixtures, base réelle | Inscription → connexion → ajout d'un favori → lecture ; accès sans cookie → 401 |
| **Architecture** | tout le dépôt | — | `internal/domain` n'importe que la stdlib ; `application` n'importe aucun adapter |

Règles de rédaction : tests en table, nommés `Test<Unité>_<cas>_<attendu>`,
horloge injectée (jamais `time.Now()` dans un test), chaque test d'intégration
nettoie ses données via une transaction annulée ou un `TRUNCATE` ciblé.

---

## 11. Client mobile — architecture MVVM

Le mobile est conservé tel quel dans son principe, avec une couche de plus pour
le rapprocher du serveur et le rendre testable.

```mermaid
flowchart TB
    subgraph V["View — widgets"]
        HV[HomeView] --- MV[MapView] --- SV[SavedView] --- FV[FeedView] --- AV[AccountView]
    end
    subgraph VMS["ViewModel — ChangeNotifier"]
        TVM[TransportViewModel] --- FVM[FavoritesViewModel] --- SVM[SocialViewModel] --- AVM[AuthViewModel]
    end
    subgraph R["Repository"]
        TR[TransportRepository] --- FR[FavoritesRepository] --- SR[SocialRepository] --- AR[AuthRepository]
    end
    subgraph DSL["DataSource"]
        API[ApiClient — Dio] --- GEO[LocationDataSource — geolocator] --- STO[SecureStorage / CookieJar]
    end
    subgraph M["Model"]
        MOD["Station · Departure · User · Favorite · Post"]
    end

    V -->|"watch / read (Provider)"| VMS
    VMS --> R
    R --> DSL
    R --> M
    VMS --> M
```

| Couche | Responsabilité | Interdiction |
|---|---|---|
| **View** | Afficher, capter les gestes | Aucun appel réseau, aucune règle métier, aucun `setState` portant de l'état métier |
| **ViewModel** | État d'écran (`loading`, `error`, données), orchestration, minuterie de rafraîchissement | Aucun import de `dio`, aucune connaissance des URL |
| **Repository** | Traduire les modèles d'API en modèles d'application, cache mémoire court, politique de réessai | Aucune dépendance à Flutter |
| **DataSource** | HTTP, géolocalisation, stockage | Aucune règle métier |
| **Model** | Données immuables, `fromJson`, méthodes de présentation pures (`nextLabel(now)`) | Aucun accès réseau |

> **Décision — ajout d'une couche Repository.**
> Aujourd'hui les ViewModels appellent directement les `Service` qui tiennent
> l'instance Dio. La couche Repository, posée entre les deux, permet de
> substituer les données en test de widget, de centraliser le cache (les arrêts
> de la carte changent peu, les horaires beaucoup) et d'isoler le mobile d'un
> changement de contrat d'API. C'est la contrepartie mobile des ports de sortie
> du serveur.

**État d'un ViewModel** — forme unique, pour que tous les écrans se comportent
pareil :

```dart
enum ViewState { idle, loading, ready, error }

class TransportViewModel extends ChangeNotifier {
  ViewState state = ViewState.idle;
  String? errorMessage;
  List<Station> stations = const [];
  DateTime? lastUpdatedAt;        // alimente « mis à jour il y a N s »
}
```

Un rafraîchissement en arrière-plan ne repasse **jamais** par `loading` : il
conserve l'affichage précédent et ne met à jour `lastUpdatedAt` qu'en cas de
succès. Un échec de rafraîchissement affiche un bandeau, pas un écran vide —
c'est déjà le comportement visé par le `silent: true` de l'application actuelle,
ici généralisé.

---

## 12. Observabilité

| Élément | Choix |
|---|---|
| Logs | `log/slog` en JSON. Champs systématiques : `ts`, `level`, `msg`, `request_id`, `method`, `path`, `status`, `duration_ms`. |
| Corrélation | Un `request_id` (ULID) généré par middleware, propagé dans le `context`, renvoyé dans l'en-tête `X-Request-Id` et inclus dans les réponses d'erreur. |
| Santé | `/healthz` : le processus répond. `/readyz` : `SELECT 1` sur la base sous 2 s. |
| Jamais journalisé | Mots de passe, hashes, jetons, clé PRIM, corps de requête d'authentification, coordonnées GPS précises (arrondies à 2 décimales en log). |
| Erreurs 5xx | Journalisées avec la pile d'appel ; le client ne reçoit que le code et le `request_id`. |

---

## 13. Dette connue et pistes ultérieures

Listées ici pour ne pas les traiter maintenant.

| Sujet | Pourquoi plus tard |
|---|---|
| Redis pour le cache des arrêts | Le cache mémoire suffit à une instance ; Redis n'a de sens qu'à partir de deux |
| Jetons de rafraîchissement | Un jeton de 24 h convient à un usage mobile ; la rotation est un sujet en soi |
| Limitation de débit distribuée | La limitation en mémoire suffit à une instance |
| Métriques Prometheus / Grafana | À faire une fois les logs structurés en place et exploités |
| Testcontainers | Après stabilisation du pipeline |
| Tests de charge (k6) | Nécessite un environnement dédié pour être significatif |
