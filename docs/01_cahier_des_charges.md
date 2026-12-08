# Cahier des charges — Flyxy Training

> Version 1.0 — 8 décembre 2026
> Auteur : Yann · Projet d'autoformation fullstack

---

## 1. Contexte

### 1.1 Le projet d'origine

**Flyxy** est une application mobile d'information voyageur en Île-de-France
(iOS / Android), accompagnée d'une API Go. Elle affiche les prochains passages
des bus, métros, RER et trams autour de l'utilisateur à partir des données
temps réel d'Île-de-France Mobilités (API PRIM / Navitia), et y ajoute une
dimension sociale : fil d'actualité, alertes trafic, likes et commentaires.

L'existant se compose de :

| Composant | Technologie | État |
|---|---|---|
| `api/` | Go + Gin + GORM + **SQLite**, architecture en couches (handlers / services / repositories) | En production sur VPS |
| `refonte_api/` | Go + Gin, **début d'architecture hexagonale**, sans base de données | Prototype, un seul endpoint |
| `client_mobile/` | Flutter + Provider + GoRouter + Dio, **MVVM** | En production (v1.0.5) |
| `site_web/` | Vite / React | Vitrine |

Le déploiement actuel est un `git pull` + `go build` + `pm2 restart` déclenché
par GitHub Actions sur une machine qui héberge aussi la base SQLite. C'est
fonctionnel, mais tout est couplé : la base vit dans le dépôt, l'environnement
de production n'est reproductible nulle part ailleurs, et il n'existe aucune
étape de test ou de lint avant mise en ligne.

### 1.2 Pourquoi ce projet

`flyxy_training` n'est pas une évolution commerciale de Flyxy : c'est un
**projet d'apprentissage** qui reprend le même domaine métier — déjà connu,
donc non bloquant — pour travailler les compétences d'ingénierie qui manquent
dans la version actuelle.

L'intérêt de reprendre Flyxy plutôt que de partir d'une idée neuve : le métier
est déjà compris et les données réelles sont disponibles, donc 100 % de l'effort
va sur l'architecture, l'infrastructure et l'outillage — ce qui est précisément
l'objet de l'exercice.

---

## 2. Objectifs

### 2.1 Objectifs pédagogiques (prioritaires)

Ce sont eux qui dictent les choix techniques, y compris quand une solution plus
simple existerait.

| # | Compétence visée | Mise en pratique dans le projet |
|---|---|---|
| OP1 | **Architecture hexagonale** (ports & adapters) | Réécriture complète de l'API : domaine pur sans dépendance externe, cas d'usage derrière des ports d'entrée, infrastructure derrière des ports de sortie |
| OP2 | **Base de données relationnelle réelle** | Migration SQLite → **PostgreSQL 17**, schéma explicite, contraintes, index, migrations versionnées |
| OP3 | **Docker** | Base, API, outils en conteneurs ; `docker compose` pour l'environnement de développement ; image API multi-stage et non-root |
| OP4 | **CI/CD** | Pipeline GitHub Actions : lint, tests unitaires, tests d'intégration sur PostgreSQL éphémère, build d'image, publication, déploiement |
| OP5 | **Tests automatisés** | Tests unitaires du domaine, tests des cas d'usage avec doublures, tests d'intégration des repositories sur une vraie base |
| OP6 | **MVVM côté mobile** | Conservation et consolidation du pattern déjà en place : View ← ViewModel ← Repository ← DataSource |
| OP7 | **Observabilité et exploitation** | Logs structurés, endpoint de santé, configuration par variables d'environnement, secrets hors du dépôt |

### 2.2 Objectifs fonctionnels

Reproduire les fonctionnalités de Flyxy, sans les élargir. Le périmètre
fonctionnel est volontairement **figé et égal à l'existant** : l'exercice porte
sur la manière de construire, pas sur ce qui est construit.

### 2.3 Hors objectifs

Explicitement exclus, pour que le projet reste terminable :

- Mise en production publique, App Store / Play Store.
- Nouvelles fonctionnalités métier (notifications push, itinéraires multimodaux
  avancés, abonnements payants).
- Le site web vitrine.
- Kubernetes, service mesh, multi-région. Docker Compose sur une seule machine
  suffit à couvrir OP3 et OP4.

---

## 3. Acteurs

```mermaid
flowchart LR
    Visiteur((Visiteur<br/>non connecté))
    Membre((Membre<br/>connecté))
    Systeme[["Système externe<br/>API PRIM / Navitia"]]
    IA[["Service IA<br/>assistant conversationnel"]]

    Visiteur --> UC1([Consulter les départs à proximité])
    Visiteur --> UC2([Rechercher un arrêt])
    Visiteur --> UC3([Calculer un itinéraire])
    Visiteur --> UC4([Lire le fil communautaire])
    Visiteur --> UC5([Créer un compte / se connecter])

    Membre --> UC1
    Membre --> UC2
    Membre --> UC3
    Membre --> UC6([Gérer ses favoris])
    Membre --> UC7([Publier / commenter / liker])
    Membre --> UC8([Gérer son profil])
    Membre --> UC9([Interroger l'assistant])

    UC1 -.-> Systeme
    UC2 -.-> Systeme
    UC3 -.-> Systeme
    UC9 -.-> IA
```

| Acteur | Description |
|---|---|
| **Visiteur** | Utilise l'application sans compte. Accès à toute l'information voyageur et en lecture au fil communautaire. |
| **Membre** | Visiteur authentifié. Ajoute favoris, publie, commente, like, gère son profil. |
| **API PRIM / Navitia** | Système externe, source unique de la donnée transport. Pas de stockage persistant des horaires côté Flyxy. |
| **Service IA** | Système externe fournissant l'assistant conversationnel, alimenté par le contexte temps réel autour de l'utilisateur. |

---

## 4. Périmètre fonctionnel

Les exigences sont identifiées `EF-xx` (exigence fonctionnelle) et priorisées
selon MoSCoW : **M** = Must, **S** = Should, **C** = Could.

### 4.1 Information voyageur

| Id | Exigence | Prio |
|---|---|---|
| EF-01 | À l'ouverture, l'application localise l'utilisateur et affiche les arrêts dans un rayon paramétrable (défaut 500 m, max 2 000 m). | M |
| EF-02 | Pour chaque arrêt, afficher les prochains départs : ligne, mode, couleur officielle, direction, quai éventuel, temps d'attente en minutes. | M |
| EF-03 | Ne retenir que les départs dans un horizon de 45 minutes, au maximum 4 par arrêt et 5 arrêts, triés par distance puis par heure. | M |
| EF-04 | Indiquer l'état de chaque départ : à l'heure, retardé, supprimé, modifié, horaire théorique. | M |
| EF-05 | Rafraîchir automatiquement les horaires toutes les 30 secondes tant que l'écran est visible. | M |
| EF-06 | Le temps d'attente est recalculé côté client à partir d'un horodatage absolu, jamais à partir d'un libellé figé par le serveur. | M |
| EF-07 | Afficher les arrêts sur une carte interactive, avec un marqueur par arrêt et une fiche au clic. | M |
| EF-08 | Rechercher un arrêt ou une adresse par autocomplétion. | M |
| EF-09 | Saisie vocale de la recherche. | C |
| EF-10 | Calculer un itinéraire entre deux points, avec détail des correspondances. | S |
| EF-11 | Afficher le détail d'une course : liste des arrêts desservis et heures de passage. | S |
| EF-12 | Afficher les perturbations déclarées sur les lignes à proximité. | S |

### 4.2 Compte et favoris

| Id | Exigence | Prio |
|---|---|---|
| EF-20 | Création de compte : prénom, nom, email, mot de passe (8 caractères minimum). | M |
| EF-21 | Connexion par email / mot de passe. Jeton d'accès en cookie `HttpOnly`, `Secure`, `SameSite=Lax`. | M |
| EF-22 | Consultation et modification du profil, dont la photo. | S |
| EF-23 | Suppression du compte, avec suppression ou anonymisation des données liées. | M |
| EF-24 | Ajouter un arrêt en favori, avec un nom et une icône personnalisés. | M |
| EF-25 | Ajouter un trajet en favori (départ → arrivée, nom personnalisé). | S |
| EF-26 | Lister et supprimer ses favoris. Les favoris d'un arrêt sont accessibles en un geste depuis l'accueil. | M |
| EF-27 | Un même arrêt ne peut être mis en favori deux fois par le même utilisateur. | M |

### 4.3 Communauté

| Id | Exigence | Prio |
|---|---|---|
| EF-30 | Publier un message, avec image facultative. | M |
| EF-31 | Lire le fil, du plus récent au plus ancien, paginé. | M |
| EF-32 | Commenter une publication. | M |
| EF-33 | Liker / retirer son like sur une publication ou un commentaire. Un like par utilisateur et par objet. | M |
| EF-34 | Modifier ou supprimer ses propres publications et commentaires. | S |
| EF-35 | Le fil indique pour chaque objet s'il est liké par l'utilisateur courant. | M |

### 4.4 Assistant

| Id | Exigence | Prio |
|---|---|---|
| EF-40 | Poser une question en langage naturel à un assistant qui connaît les départs autour de l'utilisateur. | C |
| EF-41 | L'assistant conserve l'historique de la conversation le temps de la session. | C |

---

## 5. Exigences non fonctionnelles

| Id | Catégorie | Exigence | Vérification |
|---|---|---|---|
| ENF-01 | Performance | 95 % des réponses de l'API sous 800 ms, appels à PRIM inclus. | Mesure sur `/healthz` et sur l'endpoint départs en charge légère |
| ENF-02 | Performance | L'écran d'accueil affiche quelque chose d'utile en moins de 2 s sur réseau 4G. | Mesure manuelle sur appareil réel |
| ENF-03 | Résilience | Une panne de PRIM renvoie une erreur typée (`502`/`503`), jamais une erreur 500 opaque ni un plantage. | Test d'intégration avec un serveur PRIM simulé en échec |
| ENF-04 | Résilience | Timeout de 10 s sur tout appel sortant, propagation du `context` d'annulation. | Revue de code + test |
| ENF-05 | Sécurité | Mots de passe hachés en bcrypt (coût ≥ 12). Jamais de hash ni de mot de passe dans une réponse ou un log. | Test unitaire + revue |
| ENF-06 | Sécurité | Aucun secret dans le dépôt. Configuration par variables d'environnement ; `.env.example` documenté, `.env` ignoré par git. | Scan de secrets dans la CI |
| ENF-07 | Sécurité | Toutes les requêtes SQL sont paramétrées. Aucune concaténation de valeur utilisateur. | Revue + lint |
| ENF-08 | Sécurité | Les endpoints protégés rejettent une requête sans jeton valide avec un `401`, sans révéler si la ressource existe. | Tests d'intégration |
| ENF-09 | Portabilité | `git clone && docker compose up` suffit à obtenir un environnement complet fonctionnel, base migrée et peuplée. | Vérifié sur machine vierge |
| ENF-10 | Qualité | Couverture de tests ≥ 70 % sur `internal/domain` et `internal/application`. Le pipeline échoue en dessous. | Rapport `go test -cover` en CI |
| ENF-11 | Qualité | `golangci-lint` et `dart analyze` sans avertissement. Pipeline bloquant. | CI |
| ENF-12 | Maintenabilité | Le package `domain` n'importe rien hors bibliothèque standard. Vérifié automatiquement. | Test d'architecture en CI |
| ENF-13 | Exploitabilité | Logs structurés JSON avec identifiant de corrélation par requête. Endpoints `/healthz` (vivacité) et `/readyz` (base joignable). | Revue + appel manuel |
| ENF-14 | Données | Toute évolution du schéma passe par une migration versionnée, réversible, rejouable. Aucune modification manuelle en base. | Revue + CI |
| ENF-15 | Conformité | Données personnelles limitées au strict nécessaire ; suppression de compte effective ; position géographique jamais persistée. | Revue |

---

## 6. Contraintes

### 6.1 Techniques

| Contrainte | Valeur | Raison |
|---|---|---|
| Langage serveur | Go 1.27 | Continuité avec l'existant |
| Routeur HTTP | Gin | Déjà maîtrisé, l'effort doit porter sur l'architecture |
| Base de données | PostgreSQL 17, en conteneur | OP2 et OP3 |
| Accès aux données | `pgx/v5` + SQL écrit à la main, **sans ORM** | Un ORM masque le SQL ; l'objectif est justement de l'apprendre |
| Migrations | `golang-migrate` | Standard, fichiers `up`/`down` lisibles |
| Mobile | Flutter 3.x, Dart 3.11, Provider, GoRouter, Dio | Continuité, MVVM conservé (OP6) |
| Conteneurisation | Docker + Docker Compose v2 | OP3 |
| CI/CD | GitHub Actions | OP4 |
| Source de données | API PRIM (Île-de-France Mobilités) | Gratuite, temps réel, déjà intégrée |

> **Décision — pas d'ORM.**
> L'API actuelle utilise GORM. Le remplacer par du SQL explicite via `pgx` est un
> choix pédagogique assumé : écrire les requêtes, gérer les transactions et
> mapper les lignes à la main est exactement ce qu'il s'agit d'apprendre. Le coût
> est un peu plus de code dans les adapters de persistance — contenu, puisque
> l'architecture hexagonale les isole.

### 6.2 Organisationnelles

- Projet mené **seul**, sur du temps personnel.
- Pas de budget : tous les services utilisés ont un palier gratuit suffisant.
- Développement sur **MacBook M1** (ARM64) : les images Docker doivent être
  disponibles ou buildables en `linux/arm64`.
- Dépôt Git unique (monorepo) : `server/`, `client_mobile/`, `docs/`.

### 6.3 Réglementaires

- La clé API PRIM est personnelle et ne doit jamais être exposée au client
  mobile : tous les appels passent par le serveur, qui joue le rôle de BFF.
- Les conditions d'utilisation de PRIM imposent de citer la source des données.
- RGPD : minimisation des données, droit à l'effacement (EF-23), position
  géographique traitée en mémoire et jamais stockée.

---

## 7. Livrables

| # | Livrable | Contenu |
|---|---|---|
| L1 | Documentation de conception | Les quatre documents de ce dossier |
| L2 | API Go hexagonale | `server/`, domaine testé, adapters REST / PostgreSQL / PRIM |
| L3 | Schéma et migrations | `server/migrations/`, DDL versionné, jeu de données de démonstration |
| L4 | Environnement conteneurisé | `docker-compose.yml`, `Dockerfile` multi-stage, `.env.example`, `Makefile` |
| L5 | Pipeline CI/CD | Workflows GitHub Actions : qualité, tests, build, publication, déploiement |
| L6 | Application mobile | `client_mobile/`, MVVM, branchée sur la nouvelle API |
| L7 | Suite de tests | Unitaires, cas d'usage, intégration base, intégration HTTP |
| L8 | README opérationnel | Démarrage, variables d'environnement, commandes courantes, dépannage |

---

## 8. Planning indicatif

Découpage en lots. Chaque lot est livrable indépendamment et se termine par un
pipeline vert.

```mermaid
gantt
    dateFormat YYYY-MM-DD
    axisFormat %d/%m
    title Lots de réalisation

    section Conception
    Documentation            :done, doc, 2026-12-08, 3d

    section Socle
    Docker + PostgreSQL + migrations  :l1, after doc, 5d
    Squelette hexagonal + healthz     :l2, after l1, 4d
    Pipeline CI (lint + tests)        :l3, after l2, 3d

    section Métier
    Domaine transport + adapter PRIM  :l4, after l3, 7d
    Authentification + comptes        :l5, after l4, 7d
    Favoris                           :l6, after l5, 4d
    Fil communautaire                 :l7, after l6, 7d

    section Mobile
    Branchement MVVM sur la nouvelle API :l8, after l6, 10d

    section Industrialisation
    Build + publication d'image       :l9, after l7, 3d
    Déploiement automatisé            :l10, after l9, 4d
    Observabilité + durcissement      :l11, after l10, 4d
```

| Lot | Objet | Critère de fin |
|---|---|---|
| **L1** | Socle d'infrastructure | `docker compose up` démarre PostgreSQL, les migrations s'appliquent, un client SQL se connecte |
| **L2** | Squelette hexagonal | `/healthz` et `/readyz` répondent ; le test d'architecture passe |
| **L3** | Chaîne qualité | La CI lance lint + tests sur chaque push et bloque la fusion en cas d'échec |
| **L4** | Information voyageur | Les départs à proximité sont servis par l'API, domaine couvert à 80 % |
| **L5** | Comptes | Inscription, connexion, profil, suppression ; tests d'intégration sur base réelle |
| **L6** | Favoris | CRUD complet, unicité garantie en base |
| **L7** | Communauté | Publications, commentaires, likes, pagination |
| **L8** | Mobile | L'application consomme la nouvelle API, tous les écrans fonctionnent |
| **L9** | Image | Image publiée sur le registre à chaque fusion dans `main` |
| **L10** | Déploiement | Une fusion dans `main` met à jour l'environnement cible sans intervention |
| **L11** | Exploitation | Logs structurés, corrélation, sauvegarde de la base documentée et testée |

---

## 9. Critères d'acceptation globaux

Le projet est considéré comme réussi lorsque :

1. `git clone` puis `docker compose up` donnent, sur une machine vierge, une API
   fonctionnelle avec une base migrée et peuplée, sans étape manuelle autre que
   la copie de `.env.example` vers `.env`.
2. Le package `domain` ne contient aucun import hors bibliothèque standard, et
   un test automatisé le vérifie.
3. Chaque cas d'usage est testable sans base de données ni réseau, par
   substitution des ports de sortie.
4. Un `push` déclenche lint, tests unitaires et tests d'intégration sur une
   base PostgreSQL éphémère ; un échec bloque la fusion.
5. Une fusion dans `main` produit une image publiée et déployée automatiquement.
6. L'application mobile consomme la nouvelle API, toutes les fonctionnalités du
   périmètre répondent.
7. Le remplacement de PostgreSQL par une autre persistance n'impacterait que
   `internal/adapter/out/postgres` — démontré par l'existence d'un adapter
   en mémoire utilisé par les tests.

---

## 10. Risques

| Risque | Probabilité | Impact | Réponse |
|---|---|---|---|
| Quota ou indisponibilité de l'API PRIM pendant le développement | Moyenne | Élevé | Enregistrer des réponses réelles en fixtures ; adapter PRIM substituable par un adapter de fixtures piloté par variable d'environnement |
| Sur-ingénierie de l'architecture hexagonale sur un périmètre modeste | Élevée | Moyen | Un seul niveau d'abstraction par port ; pas de port sans deuxième implémentation réelle ou de test |
| Projet mené seul, perte de rythme | Élevée | Élevé | Lots courts, chacun livrable et vert en CI ; aucun lot ne dépasse une semaine |
| Images Docker indisponibles en ARM64 | Faible | Moyen | Vérifier le support multi-arch dès le choix d'une image ; PostgreSQL et Go sont multi-arch officiellement |
| Dérive du périmètre vers de nouvelles fonctionnalités | Moyenne | Moyen | Périmètre figé en §4 ; toute idée nouvelle va dans un fichier `IDEAS.md`, pas dans le code |
| Migration mobile plus lourde que prévu (contrats d'API différents) | Moyenne | Moyen | Figer le contrat d'API avant le lot L8 ; conserver la forme des réponses existantes partout où c'est possible |

---

## 11. Glossaire

| Terme | Définition |
|---|---|
| **PRIM** | Plateforme Régionale d'Information pour la Mobilité, portail open data d'Île-de-France Mobilités. Expose une API Navitia. |
| **Navitia** | API open source d'information voyageur, agrégeant les données de plusieurs réseaux. |
| **stop_area** | Zone d'arrêt au sens Navitia : regroupe les quais d'une même station (ex. `stop_area:IDFM:71556`). |
| **stop_point** | Point d'arrêt précis : un quai, un poteau de bus. |
| **vehicle_journey** | Une course précise d'un véhicule sur une ligne, à un horaire donné. |
| **GTFS / GTFS-RT** | Formats standards d'échange de données de transport, théorique et temps réel. |
| **BFF** | *Backend For Frontend* : serveur dédié à un client, qui simplifie et agrège des API tierces. |
| **Port** | Interface définie par l'application, décrivant un besoin (sortie) ou un service rendu (entrée). |
| **Adapter** | Implémentation concrète d'un port, tournée vers une technologie précise. |
| **MVVM** | *Model-View-ViewModel* : la vue observe un ViewModel qui porte l'état et la logique de présentation. |
