# Contribuer à Flyxy Training

Projet mené seul, mais avec la discipline d'un projet à plusieurs : c'est l'un
des objectifs pédagogiques. Les règles ci-dessous ne sont pas de la cérémonie —
elles existent pour que l'historique reste lisible dans six mois et pour que
chaque changement soit relu une fois à froid avant d'entrer dans `main`.

Ce document rassemble les conventions déjà posées au
[§9.3 de la conception technique](docs/02_conception_technique.md) et au
[§1 de la feuille de route](docs/05_feuille_de_route.md). En cas de divergence,
ces documents font foi.

---

## 1. Principes

| Règle | Détail |
|---|---|
| **Une branche par ticket** | Un ticket = une branche = une PR, même seul |
| **Une PR par ticket** | La PR est l'endroit où tu relis ton propre travail à froid |
| **Jamais de poussée directe sur `main`** | Protection activée dès FLX-035 |
| **Le numéro du ticket partout** | Dans la branche, dans chaque commit, dans le titre de la PR |
| **Pas de ticket hors backlog** | Une idée nouvelle va dans [IDEAS.md](IDEAS.md). Le périmètre est figé (§4 du CDC) |
| **Un ticket bloqué plus de 2 h** | Tu le notes dans la PR, tu passes à un ticket non bloquant, tu y reviens |

---

## 2. Branches

`main` est **toujours déployable** : CI verte obligatoire, pas de poussée
directe, historique linéaire.

Le travail se fait sur une branche courte, nommée ainsi :

```
<type>/FLX-<numéro>-<description-courte-en-kebab-case>
```

| Type | Quand |
|---|---|
| `feature/` | Nouvelle fonctionnalité ou nouveau composant |
| `fix/` | Correction d'un comportement défectueux |
| `docs/` | Documentation seule, aucun code touché |
| `refactor/` | Restructuration sans changement de comportement observable |

Exemples :

```
feature/FLX-042-filtre-departs
fix/FLX-061-cookie-secure
docs/FLX-002-conventions-contribution
refactor/FLX-058-extraction-port-horaires
```

La description tient en trois ou quatre mots, en minuscules, sans accent. Une
fois la PR fusionnée, la branche est supprimée.

---

## 3. Commits — Conventional Commits

### Format

```
<type>(<scope>): FLX-<numéro> <description à l'infinitif, en minuscule>
```

Exemple :

```
feat(domain): FLX-042 filtrer les départs au-delà de 45 min
```

### Types

| Type | Usage |
|---|---|
| `feat` | Ajout de comportement |
| `fix` | Correction de comportement |
| `refactor` | Restructuration à comportement constant |
| `test` | Ajout ou correction de tests seuls |
| `docs` | Documentation seule |
| `chore` | Outillage, dépendances, configuration de dépôt |
| `ci` | Workflows GitHub Actions |
| `build` | Dockerfile, Makefile, compilation |
| `perf` | Amélioration de performance mesurée |

### Scopes

Le scope situe le changement dans l'architecture. Il est optionnel quand le
changement est transverse.

| Scope | Périmètre |
|---|---|
| `domain` | `server/internal/domain/**` |
| `app` | `server/internal/application/**` |
| `http` | adapters d'entrée REST |
| `postgres` | adapters de persistance |
| `prim` | adapters PRIM / Navitia |
| `migrations` | `server/migrations/**` |
| `mobile` | `client_mobile/**` |
| `docker` | Dockerfiles, Compose |
| `ci` | workflows |
| `docs` | `docs/**` et fichiers racine |

### Règles de rédaction

- Description **à l'infinitif**, pas au participe passé : `ajouter`, pas `ajouté`.
- Pas de point final, 72 caractères maximum sur la première ligne.
- Un commit = un changement cohérent. Si le message a besoin d'un « et », c'est
  probablement deux commits.
- Le corps du message, séparé par une ligne vide, explique **pourquoi** — le
  diff dit déjà *quoi*.

```
fix(postgres): FLX-061 forcer SameSite=Lax sur le cookie de session

Le cookie était émis sans SameSite, donc traité comme None par Chrome,
ce qui l'exposait en requête tierce. EF-21 impose Lax.
```

### Changement cassant

Un changement d'API ou de schéma non rétrocompatible porte un `!` et une note :

```
feat(http)!: FLX-078 passer la pagination au curseur

BREAKING CHANGE: le paramètre `page` est remplacé par `cursor`.
```

---

## 4. Cycle d'une pull request

```mermaid
flowchart LR
    A["Ticket choisi<br/>dans la feuille de route"] --> B["Branche créée<br/>depuis main à jour"]
    B --> C["Commits<br/>Conventional Commits"]
    C --> D["make lint<br/>make test"]
    D --> E["Poussée<br/>+ PR ouverte"]
    E --> F["CI"]
    F -->|rouge| C
    F -->|verte| G["Auto-relecture<br/>du diff complet"]
    G --> H["Fusion squash<br/>dans main"]
    H --> I["Branche supprimée<br/>ticket coché"]
```

### En détail

**1. Avant de commencer**

```bash
git checkout main && git pull
git checkout -b feature/FLX-042-filtre-departs
```

Relis les critères d'acceptation du ticket. Ce sont eux qui disent quand tu as
fini — pas ton impression que le code marche.

**2. Pendant**

Commits petits et fréquents. Vérifie en local avant de pousser :

```bash
make lint
make test
```

**3. À l'ouverture de la PR**

Le titre reprend le ticket : `FLX-042 — Filtrer les départs au-delà de 45 min`.
Le gabarit ([`.github/pull_request_template.md`](.github/pull_request_template.md))
se remplit automatiquement : renseigne chaque section, et coche la DoD **après
l'avoir vérifiée**, pas par principe.

Si le travail n'est pas terminé, ouvre la PR en **brouillon**. Une PR ouverte
tôt sert de carnet de bord pour le ticket.

**4. Relecture de ton propre travail**

Avant de fusionner, relis l'onglet « Files changed » en entier. C'est l'étape
qui a le plus de valeur sur un projet solo : tu vois ton diff comme un tiers,
hors du contexte dans lequel tu l'as écrit. Tu y trouveras des `fmt.Println`
oubliés, des commentaires faux, des noms approximatifs.

**5. Fusion**

Fusion autorisée seulement si la CI est verte et la DoD complète. **Squash and
merge**, pour garder un historique linéaire : un ticket devient un commit dans
`main`. Vérifie le message de squash — GitHub propose une concaténation à
nettoyer en un message Conventional Commits.

Puis supprime la branche et coche le ticket dans la feuille de route.

---

## 5. Définition de « terminé »

Valable pour **tous** les tickets, sans exception :

1. Le code compile et `make lint` ne renvoie rien.
2. Les critères d'acceptation du ticket sont tous vérifiés, à la main au moins une fois.
3. Les tests prévus par le ticket existent et passent.
4. La CI est verte sur la branche.
5. Aucun secret, aucune clé, aucun `.env` ajouté au dépôt.
6. Si le ticket change une décision de la documentation, la documentation est mise à jour **dans la même PR**.

Le point 6 est celui qu'on oublie. Une documentation qui décrit une
architecture abandonnée est pire que pas de documentation.

---

## 6. Style de code

Le style n'est pas une affaire de goût ici : il est imposé par les outils, et
la CI échoue si le résultat diffère.

| Partie | Outils | Commande |
|---|---|---|
| Go | `gofmt`, `go vet`, `golangci-lint` (config `server/.golangci.yml`) | `make lint` |
| Dart / Flutter | `dart format`, `flutter analyze` (`analysis_options.yaml`) | `make lint` |
| Tous fichiers | [`.editorconfig`](.editorconfig) : indentation, fins de ligne, encodage | automatique dans l'IDE |

`make lint` en local doit donner exactement le même résultat que la CI. Si ce
n'est pas le cas, c'est un bug d'outillage à corriger en priorité.

---

## 7. Secrets

Aucun secret dans le dépôt, jamais, même dans une branche non fusionnée —
l'historique Git garde tout.

- Les variables vivent dans `.env`, ignoré par git.
- Leur liste et des valeurs de développement sont dans `server/.env.example`,
  versionné.
- La clé API PRIM est personnelle et ne sort jamais du serveur.
- Un scan de secrets tourne en CI (FLX-034) et bloque la fusion.

Si un secret est poussé par accident : considère-le compromis, révoque-le
immédiatement à la source, puis nettoie l'historique. L'ordre compte — nettoyer
l'historique sans révoquer ne protège de rien.

---

## 8. Documentation

| Changement | Où le refléter |
|---|---|
| Décision d'architecture | `docs/02_conception_technique.md`, dans un encadré **Décision** avec sa justification |
| Schéma de base | `docs/03_schema_bdd.md` + une migration versionnée |
| Écran ou parcours | `docs/04_ui_ux.md` |
| Avancement d'un ticket | `docs/05_feuille_de_route.md` |
| Commande ou prérequis | [`README.md`](README.md) |
| Idée hors périmètre | [`IDEAS.md`](IDEAS.md) |

Les diagrammes sont en **Mermaid**, rendus nativement par GitHub.
