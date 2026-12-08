# Documentation UI / UX — Flyxy Training

> Version 1.0 — 8 décembre 2026
> Plateformes : iOS 15+ / Android 8+ · Flutter 3.x
> Architecture de présentation : **MVVM** (conservée depuis Flyxy)

---

## 1. Intention de design

### 1.1 Le problème de l'utilisateur

Quelqu'un ouvre Flyxy **debout, dehors, souvent en marchant, parfois sous la
pluie, d'une seule main**. La question est toujours la même : *dans combien de
temps part mon prochain véhicule, et d'où ?* La réponse doit être lisible en
une seconde, sans interaction.

Tout le reste — carte, recherche, itinéraire, fil communautaire — est
secondaire et ne doit jamais retarder cette réponse.

### 1.2 Principes

| # | Principe | Conséquence concrète |
|---|---|---|
| P1 | **L'information d'abord** | Les prochains départs sont visibles sans toucher l'écran, dès l'ouverture, avant même que la carte soit chargée |
| P2 | **Un chiffre vaut mieux qu'une phrase** | « 4 min », pas « Prochain passage dans environ 4 minutes » |
| P3 | **Codes du réseau, pas codes de l'app** | Les lignes gardent leur couleur et leur forme officielles : un cercle jaune marqué 1 est le métro 1, pas une pastille de notre palette |
| P4 | **Surfaces pleines, pas d'effets** | Le glassmorphism a été retiré de Flyxy : illisible sur fond de carte, coûteux en GPU. Surfaces opaques, séparateurs fins |
| P5 | **Jamais d'écran vide par la faute du réseau** | Un rafraîchissement raté conserve l'affichage précédent et le date (« il y a 42 s ») |
| P6 | **Zone du pouce** | Toute action fréquente est atteignable dans le tiers bas de l'écran |
| P7 | **Le compte est facultatif** | Consulter les horaires ne demande jamais de se connecter. L'authentification n'apparaît qu'au moment où elle est nécessaire |

> **Décision — abandon du glassmorphism, confirmée.**
> La première version de Flyxy posait des panneaux flous et translucides sur une
> photographie de fond. Les captures d'écran de l'époque montrent le problème :
> sur la partie claire de l'image, un libellé « 0 min » en brun sur fond gris
> passe sous le seuil de contraste. Le thème actuel (`theme.dart`) a basculé sur
> des surfaces opaques façon Plans iOS. Ce projet conserve ce choix et le
> formalise ici.

---

## 2. Design system

### 2.1 Couleurs

Reprises telles quelles de `client_mobile/lib/core/theme.dart`, qui sert de
référence unique. Thème sombre uniquement en v1.

| Rôle | Jeton | Valeur | Usage |
|---|---|---|---|
| Fond général | `background` | `#1C1C1E` | Fond d'écran, barres |
| Surface | `surface` | `#2C2C2E` | Cartes, feuilles, barre d'onglets |
| Surface élevée | `surfaceElevated` | `#3A3A3C` | Champs de saisie, état pressé |
| Séparateur | `separator` | `#38383A` | Filets de 0,5 pt |
| Texte principal | `label` | `#FFFFFF` | Titres, valeurs |
| Texte secondaire | `labelSecondary` | `#9E9EA7` | Sous-titres, directions |
| Texte tertiaire | `labelTertiary` | `#6C6C70` | Onglets inactifs, mentions |
| Accent | `accent` | `#0A84FF` | Actions, liens, sélection |
| Favori | `favorite` | `#FFD60A` | Étoile des favoris |
| Destructif | `destructive` | `#FF453A` | Suppression, retard important |
| Succès | `success` | `#30D158` | Confirmation, à l'heure |

**Couleurs de lignes.** Elles ne viennent **pas** de cette palette : l'API
renvoie `line_color` et `line_text_color`, couleurs officielles du réseau. La
couleur du texte posé sur un badge est calculée par contraste si l'API ne la
fournit pas : luminance relative du fond > 0,5 → texte `#000000`, sinon
`#FFFFFF`.

### 2.2 Typographie

Police système (SF Pro sur iOS, Roboto sur Android) — c'est la seule qui soit
déjà chargée, rendue nativement, et qui suit les réglages d'accessibilité.

| Style | Taille | Graisse | Usage |
|---|---|---|---|
| `title` | 22 | 700 | Titre d'écran |
| `headline` | 17 | 600 | Titre de section, barre de navigation |
| `body` | 16 | 400 | Texte courant, noms d'arrêts |
| `callout` | 15 | 600 | Nom de direction dans une carte de départ |
| `countdown` | 20 | 700 | **Le temps d'attente** — plus grand que tout le reste de la carte |
| `caption` | 13 | 400 | Mentions, horodatages |
| `badge` | 13 | 700 | Code de ligne dans un badge |

L'échelle respecte le réglage système de taille de texte jusqu'à 200 %. Les
cartes de départ s'agrandissent en hauteur plutôt que de tronquer.

### 2.3 Espacement, rayons, élévation

| Jeton | Valeur | Jeton | Valeur |
|---|---|---|---|
| `spacing.xs` | 4 | `radius.card` | 12 |
| `spacing.sm` | 8 | `radius.sheet` | 14 |
| `spacing.md` | 12 | `radius.field` | 10 |
| `spacing.lg` | 16 | `radius.pill` | 100 |
| `spacing.xl` | 24 | | |

Aucune ombre portée. La hiérarchie se lit par la couleur de surface et par les
séparateurs, comme dans Plans iOS. Un panneau posé **sur la carte** reçoit un
contour de 0,5 pt (`separator`) pour s'en détacher — c'est le seul cas.

### 2.4 Badges de ligne

La forme encode le mode, ce qui permet de reconnaître une ligne même en
périphérie du regard.

| Mode | Forme | Préfixe | Exemple |
|---|---|---|---|
| Métro | cercle | `M` | ⬤ 1 |
| RER | carré arrondi | `RER` | ▢ A |
| Train / Transilien | carré arrondi | `TRAIN` | ▢ H |
| Tramway | rectangle arrondi | `T` | ▭ T3a |
| Bus | rectangle arrondi | `BUS` | ▭ 206 |
| Marche (itinéraire) | pictogramme | — | 🚶 |

Si le code de ligne est absent ou illisible, le badge affiche le pictogramme du
mode. Le badge n'est jamais le seul porteur d'information : le nom de la ligne
est toujours accessible en texte pour les lecteurs d'écran.

### 2.5 États des départs

| Statut API | Rendu | Couleur du temps |
|---|---|---|
| `on_time` | temps seul | `label` |
| `delayed` | temps + « +N min » | `destructive` |
| `cancelled` | « Supprimé », temps barré | `destructive` |
| `modified` | temps + point d'information | `label` |
| `no_data` | temps + mention « théorique » | `labelSecondary` |

Moins de 60 secondes → **« à l'approche »** plutôt que « 0 min ». C'est déjà le
comportement de `Direction.nextLabel` dans l'application actuelle, et il est
conservé : « 0 min » laisse croire à une erreur, « à l'approche » décrit la
réalité.

---

## 3. Architecture de navigation

```mermaid
flowchart TB
    START([Lancement]) --> HOME

    subgraph TABS["Barre d'onglets — 4 branches persistantes"]
        HOME["🗺️ Accueil<br/>carte + prochains départs"]
        SAVED["⭐ Favoris"]
        FEED["💬 Communauté"]
        PROFILE["👤 Profil"]
    end

    HOME --> SEARCH["Recherche<br/>plein écran, modale"]
    HOME --> STOP["Fiche d'arrêt<br/>feuille"]
    HOME --> FULLMAP["Carte plein écran"]
    SEARCH --> ITIN["Résultats d'itinéraire"]
    ITIN --> ITINDET["Détail d'un trajet"]
    STOP --> COURSE["Détail d'une course"]

    FEED --> POSTNEW["Nouvelle publication"]
    FEED --> POSTDET["Publication + commentaires"]

    PROFILE -->|non connecté| LOGIN["Connexion"]
    LOGIN --> REGISTER["Inscription"]
    PROFILE -->|connecté| ACCOUNT["Compte"]

    TABS -.->|bouton flottant| CHAT["Assistant<br/>feuille modale"]
```

Navigation assurée par **GoRouter** avec `StatefulShellRoute.indexedStack` :
chaque onglet conserve son état et sa pile. Revenir sur l'accueil après un
passage par le fil ne recharge pas la carte.

| Niveau | Présentation |
|---|---|
| Onglets | `indexedStack`, état conservé |
| Fiche d'arrêt, assistant, choix d'icône | feuille modale, hauteur adaptée au contenu |
| Recherche | plein écran, transition en fondu, fond semi-opaque |
| Détails (course, publication, trajet) | empilement classique, retour par glissement |

---

## 4. Écrans

### 4.1 Accueil

Disposition inspirée de Plans iOS : la carte occupe tout l'espace, les
informations sont posées dessus.

```
┌─────────────────────────────────┐
│  🔍  Où allez-vous ?      🎙️  │ ← barre flottante, haut
├─────────────────────────────────┤
│                                 │
│         CARTE INTERACTIVE       │
│    ● arrêts  ◉ position         │
│                                 │
│                          ⊕ ✨   │ ← recentrer · assistant
├═════════════════════════════════┤ ← poignée de la feuille
│ ⭐ Maison   🚆 Ardouin          │ ← favoris, défilement horizontal
│                                 │
│ Prochains départs    il y a 12 s│
│ ┌─────────────────────────────┐ │
│ │ ⬤1  La Défense        4 min │ │
│ │     Château de Vincennes 9  │ │
│ └─────────────────────────────┘ │
│ ┌─────────────────────────────┐ │
│ │ ▭206 Gare de Noisy  à l'app.│ │
│ │      Place de Verdun    7   │ │
│ └─────────────────────────────┘ │
├─────────────────────────────────┤
│ 🗺️      ⭐      💬      👤    │ ← onglets
└─────────────────────────────────┘
```

| Élément | Comportement |
|---|---|
| Barre de recherche | Ouvre l'écran de recherche. Le micro l'ouvre directement en écoute |
| Carte | Centrée sur l'utilisateur, zoom 15. Un marqueur par arrêt, groupé par mode. Appui sur un marqueur → fiche d'arrêt |
| Feuille glissante | Trois positions : repliée (favoris seuls), moyenne (3 départs), étendue (liste complète) |
| Favoris | Pastilles horizontales. Appui → fiche d'arrêt. Absents si non connecté ou si aucun favori |
| Carte de départ | Badge de ligne + jusqu'à 2 directions, chacune avec son temps. Appui → détail de la course |
| Horodatage | « il y a N s » sous le titre de section, mis à jour chaque seconde |
| Rafraîchissement | Automatique toutes les 30 s, silencieux. Tirer vers le bas force une mise à jour |

**États de l'écran**

| État | Rendu |
|---|---|
| Première charge | Carte en fond neutre + 3 cartes de départ en *skeleton* |
| Localisation refusée | Encart explicatif, bouton « Ouvrir les réglages », champ de recherche toujours utilisable |
| Aucun arrêt à proximité | « Aucun arrêt dans un rayon de 500 m » + bouton « Élargir à 2 km » |
| API indisponible | Bandeau orange « Horaires indisponibles — dernière mise à jour à 17:42 ». Les données précédentes restent affichées (P5) |
| Hors ligne | Bandeau « Hors connexion ». Les favoris restent visibles grâce aux libellés mis en cache |

### 4.2 Recherche

Plein écran, clavier ouvert immédiatement. Autocomplétion à partir de
2 caractères, requête lancée après 250 ms sans frappe.

- Résultats groupés : **Arrêts** puis **Adresses**.
- Chaque résultat affiche les badges des lignes desservies.
- Historique des 5 dernières recherches quand le champ est vide.
- Micro : écoute en direct, transcription affichée au fur et à mesure, recherche
  lancée à la fin de la phrase. Un échec de reconnaissance ramène au clavier
  sans message d'erreur bloquant.
- Sélectionner un arrêt ouvre sa fiche ; sélectionner une adresse propose
  « Itinéraire vers… ».

### 4.3 Fiche d'arrêt

Feuille modale, titre = nom de l'arrêt, action étoile en haut à droite.

- Liste des lignes desservant l'arrêt, chacune avec ses 2 à 4 prochains passages.
- Groupement par mode : métro, RER, tram, bus.
- Appui sur une ligne → détail de la course (arrêts desservis et horaires).
- L'étoile ajoute en favori. Si l'utilisateur n'est pas connecté, une feuille
  propose la connexion, puis **termine l'action** une fois connecté — l'intention
  n'est pas perdue.

### 4.4 Itinéraire

- Saisie origine / destination, avec « Ma position » en premier choix.
- Résultats : durée totale, heure de départ et d'arrivée, nombre de
  correspondances, frise des modes avec les badges de ligne.
- Détail : chaque section avec ligne, direction, arrêts intermédiaires
  dépliables, temps de marche.

### 4.5 Favoris

Deux sections : **Arrêts** et **Trajets**.

- Chaque arrêt favori affiche son prochain passage en direct — c'est l'intérêt
  de l'écran, sinon c'est un simple carnet d'adresses.
- Glissement vers la gauche : supprimer. Appui long : renommer, changer l'icône.
- Non connecté : écran d'invitation expliquant ce que les favoris apportent, et
  un bouton de connexion.

### 4.6 Communauté

- Fil antichronologique, pagination par curseur, chargement à l'approche du bas.
- Carte de publication : avatar, nom, horodatage relatif, texte, image
  éventuelle, compteurs de likes et de commentaires.
- Like : réaction **optimiste** — l'icône change immédiatement, le compteur
  s'ajuste, et revient en arrière avec un message discret si l'appel échoue.
- Lecture possible sans compte ; publier, commenter ou liker demande la connexion.
- Bouton de composition flottant en bas à droite.

### 4.7 Compte

- Non connecté : connexion, avec lien vers l'inscription.
- Connecté : avatar modifiable, nom, email, accès aux favoris, déconnexion, et
  suppression du compte en bas, en rouge, derrière une confirmation qui demande
  de saisir son mot de passe.

### 4.8 Assistant

Feuille modale occupant 80 % de la hauteur, ouverte par le bouton flottant.
Conversation simple, l'historique vit le temps de la session. Il reçoit en
contexte les départs autour de l'utilisateur, ce qui lui permet de répondre à
« c'est quoi le prochain bus pour la gare ? ».

---

## 5. MVVM côté mobile

### 5.1 Découpage

```mermaid
flowchart LR
    subgraph View
        W["Widget<br/>Consumer / Selector"]
    end
    subgraph ViewModel
        VM["ChangeNotifier<br/>state · data · errorMessage · lastUpdatedAt"]
    end
    subgraph Repository
        R["Mapping · cache · réessai"]
    end
    subgraph DataSource
        API["ApiClient (Dio)"]
        GEO["LocationDataSource"]
    end

    W -->|intentions| VM
    VM -->|notifyListeners| W
    VM --> R
    R --> API
    R --> GEO
```

| Couche | Fait | Ne fait pas |
|---|---|---|
| **View** | Afficher l'état, transmettre les gestes | Appeler le réseau, contenir une règle, détenir de l'état métier |
| **ViewModel** | Porter l'état d'écran, orchestrer, gérer la minuterie de rafraîchissement | Connaître une URL, importer Dio |
| **Repository** | Traduire JSON → modèles, mettre en cache, réessayer | Dépendre de Flutter |
| **DataSource** | HTTP, géolocalisation, stockage | Toute règle métier |
| **Model** | Données immuables, `fromJson`, calculs purs d'affichage | Tout accès réseau |

### 5.2 État standard

```dart
enum ViewState { idle, loading, ready, error }

abstract class BaseViewModel extends ChangeNotifier {
  ViewState state = ViewState.idle;
  String? errorMessage;
  DateTime? lastUpdatedAt;

  bool get hasData;
  bool get isInitialLoad => state == ViewState.loading && !hasData;
}
```

Deux conséquences visibles à l'écran, voulues :

- `isInitialLoad` distingue le premier chargement (skeleton) d'un
  rafraîchissement (rien ne bouge, sauf l'horodatage).
- une erreur alors que `hasData` est vrai donne un **bandeau**, jamais un écran
  d'erreur plein — application directe de P5.

### 5.3 Tableau des ViewModels

| ViewModel | État porté | Déclencheurs |
|---|---|---|
| `TransportViewModel` | position, arrêts, départs, perturbations | Ouverture de l'accueil, minuterie 30 s, tirer-rafraîchir, retour au premier plan |
| `SearchViewModel` | requête, suggestions, historique, écoute vocale | Frappe (anti-rebond 250 ms), appui sur le micro |
| `JourneyViewModel` | origine, destination, résultats | Validation du formulaire |
| `FavoritesViewModel` | arrêts et trajets favoris, prochains passages | Ouverture de l'onglet, ajout / suppression, connexion |
| `SocialViewModel` | pages du fil, curseur, chargement | Ouverture de l'onglet, défilement, publication |
| `PostDetailsViewModel` | publication, commentaires | Ouverture du détail |
| `AuthViewModel` | session, profil | Démarrage de l'app, connexion, déconnexion |
| `ChatViewModel` | messages, saisie en cours | Ouverture de l'assistant |

### 5.4 Règles de rafraîchissement

| Règle | Raison |
|---|---|
| La minuterie démarre à l'affichage de l'écran et s'arrête à sa disparition | Ne pas consommer de données ni de batterie en arrière-plan |
| Mise en arrière-plan → arrêt ; retour au premier plan → rafraîchissement immédiat | Les horaires affichés après 10 minutes dans la poche sont faux |
| Un rafraîchissement silencieux ne touche pas `state` | Évite le clignotement de la liste |
| Le temps d'attente est recalculé **chaque seconde côté client** à partir de `expected_time` | EF-06 : un libellé figé par le serveur vieillit |
| Deux rafraîchissements ne se chevauchent pas | Un appel en cours annule le suivant plutôt que d'empiler |

---

## 6. Accessibilité

Cible : **WCAG 2.1 niveau AA** sur les critères applicables à une application
mobile.

| Critère | Mise en œuvre | Vérification |
|---|---|---|
| Contraste du texte | ≥ 4,5:1 pour le texte courant, ≥ 3:1 pour le texte ≥ 18 pt. La palette du §2.1 est conforme sur `background` et `surface` | Calcul de contraste sur chaque paire de jetons, consigné dans le design system |
| Contraste des badges de ligne | Couleur du texte calculée par luminance, jamais héritée du thème | Test unitaire sur la fonction de contraste |
| Taille des cibles | 44 × 44 pt minimum, y compris les marqueurs de carte et l'étoile des favoris | Revue par écran |
| Taille de texte | Suit le réglage système jusqu'à 200 %, sans troncature | Test manuel aux tailles extrêmes |
| Lecteur d'écran | Chaque carte de départ expose un libellé complet : « Métro ligne 1, direction La Défense, prochain passage dans 4 minutes, à l'heure ». Les badges décoratifs sont masqués | VoiceOver et TalkBack, parcours complet |
| Couleur jamais seule | Un retard est signalé par la couleur **et** par « +3 min » ; une suppression par la couleur **et** le mot « Supprimé » | Revue |
| Mouvement | Les animations respectent « réduire les animations » du système ; la carte ne s'anime pas pendant un rafraîchissement | Test manuel |
| Navigation au clavier | Ordre de focus logique sur les formulaires de connexion et d'inscription | Test sur clavier externe |

---

## 7. Micro-interactions

| Interaction | Détail |
|---|---|
| Ajout d'un favori | L'étoile se remplit immédiatement, retour haptique léger, appel en arrière-plan. Échec → retour en arrière + message discret |
| Like | Même principe optimiste |
| Tirer-rafraîchir | Indicateur standard de la plateforme, horodatage mis à jour à la fin |
| Chargement initial | Skeletons aux dimensions réelles des cartes, pour éviter le saut de mise en page |
| Ouverture d'une feuille | 250 ms, courbe `easeOutCubic` |
| Changement d'onglet | Instantané, sans transition — l'état est conservé |
| Passage sous la minute | Transition du chiffre vers « à l'approche », sans animation tapageuse |
| Erreur réseau | Bandeau glissant depuis le haut, disparition automatique après 4 s, action « Réessayer » |

---

## 8. Contenus et ton

- **Tutoiement : non.** L'application vouvoie, comme les affichages du réseau.
- Messages courts, qui disent ce qui se passe et ce que l'on peut faire :
  - au lieu de « Erreur 503 » → « Horaires indisponibles. Dernière mise à jour à 17:42. »
  - au lieu de « Aucun résultat » → « Aucun arrêt à moins de 500 m. Élargir à 2 km ? »
  - au lieu de « Permission refusée » → « Flyxy a besoin de votre position pour trouver les arrêts autour de vous. »
- Les horaires sont affichés en heure locale (`Europe/Paris`), au format 24 h.
- Mention obligatoire de la source : « Données Île-de-France Mobilités », dans
  l'écran Profil → À propos.

---

## 9. Écrans à produire

| # | Écran | Priorité | Dépendances serveur |
|---|---|---|---|
| 1 | Accueil (carte + feuille de départs) | M | `/stations/nearby` |
| 2 | Recherche + saisie vocale | M | `/places` |
| 3 | Fiche d'arrêt | M | `/stations/{id}/departures` |
| 4 | Favoris | M | `/me/favorites/*` |
| 5 | Connexion / Inscription | M | `/auth/*` |
| 6 | Compte | S | `/me` |
| 7 | Fil communautaire | M | `/posts` |
| 8 | Publication + commentaires | M | `/posts/{id}/comments` |
| 9 | Composition | M | `POST /posts` |
| 10 | Itinéraire : saisie, résultats, détail | S | `/journeys` |
| 11 | Détail d'une course | S | `/vehicle-journeys/{id}` |
| 12 | Carte plein écran | S | `/stations/nearby` |
| 13 | Assistant | C | `/chat` |

---

## 10. Pistes ultérieures

| Piste | Note |
|---|---|
| Thème clair | La palette est déjà en jetons : seules les valeurs changent. Reporté faute de temps de test en extérieur |
| Widget d'écran d'accueil | Forte valeur d'usage — afficher le prochain passage sans ouvrir l'app — mais demande du code natif des deux côtés |
| Notifications de perturbation | Suppose un abonnement par ligne et un envoi côté serveur. Hors périmètre |
| Mode hors ligne étendu | Conserver les derniers départs connus avec un horodatage visible |
| Retour haptique enrichi | Après validation du retour haptique de base |
