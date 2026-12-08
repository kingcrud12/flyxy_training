# Coaching blocs 3 & 4 — couverture du référentiel par le projet

> Version 1.0 — 8 décembre 2026
> Référence : [Feuille de route](05_feuille_de_route.md) · [Conception technique](02_conception_technique.md)
> Titre visé : RNCP 35419 « Expert en ingénierie du logiciel », niveau 7, Groupe ESIEA INTECH

---

## 1. À quoi sert ce document

`flyxy_training` a été conçu comme un exercice d'apprentissage fullstack. Ce
document le relit sous un autre angle : **est-ce que réaliser ce projet fait
travailler les 9 compétences des blocs 3 et 4 du référentiel ?**

La réponse est non, pas en l'état. Le projet couvre le bloc 3 de façon
remarquable, le bloc 4 à moitié, et laisse une compétence entière hors champ.
Ce document :

1. établit la couverture réelle, compétence par compétence, ticket par ticket ;
2. nomme les angles morts ;
3. ajoute **24 tickets** répartis en 6 epics pour que la couverture devienne
   complète ;
4. définit le protocole de travail qui transforme chaque epic terminé en
   matière d'examen rédigée.

### Le rappel qui cadre tout

| Bloc | Code | Intitulé officiel | Compétences |
|---|---|---|---|
| 3 | RNCP35419BC03 | Intégration, industrialisation et déploiement de logiciel | C.10 à C.13 |
| 4 | RNCP35419BC04 | Conception avancée de l'architecture de logiciel | C.14 à C.18 |

---

## 2. Couverture actuelle du référentiel

| Compétence | Couverture | Porté par | Ce qui manque |
|---|---|---|---|
| **C.10** — Modéliser un domaine métier, intégrer des composants externes, qualité du code | **Forte** | EPIC 4 (FLX-040→044), EPIC 5 (FLX-060), EPIC 7 (FLX-080), schéma BDD, adapter PRIM (FLX-045→046), `golangci-lint` (FLX-030) | Rien de structurel. Les patterns GoF ne sont jamais nommés. |
| **C.11** — Suivre les demandes utilisateurs, maintenance corrective / évolutive / adaptative | **Faible** | Backlog FLX-xxx, conventions (FLX-002), protection de branche (FLX-035) | Aucun outil de ticketing réellement utilisé. Aucune anomalie qualifiée. La typologie des maintenances n'est jamais pratiquée. Pas de métriques DORA. |
| **C.12** — Automatiser le build, tests unitaires / fonctionnels / d'intégration | **Forte** | EPIC 3 entier (FLX-030→035), stratégie de tests §10, seuil 70 %, PostgreSQL éphémère | Rien. C'est la compétence la mieux servie du projet. |
| **C.13** — Industrialiser, documenter le déploiement | **Forte** | EPIC 1 (FLX-010→018), EPIC 9 (FLX-110→114), EPIC 10 (FLX-120→123) | Rien. Multi-stage, non-root, compose, CD, rollback, sauvegarde, observabilité : tout y est. |
| **C.14** — Concevoir l'architecture depuis les exigences et les attributs qualité | **Moyenne** | Les docs 01 et 02 *sont* un dossier d'architecture : diagrammes Mermaid, table ENF-01→15, encadrés **Décision** | ISO/IEC 25010 n'est jamais nommé. Aucun scénario de qualité en 6 éléments. Les encadrés Décision ne sont pas des fichiers ADR. Le modèle C4 n'est pas nommé. Aucune évaluation ATAM. |
| **C.15** — Faire évoluer un existant, reprendre l'historique, transmettre à un tiers | **Faible** | §1.1 décrit l'existant, §13 liste la dette connue | **Le gisement le plus mal exploité du projet.** `flyxy_training` est une reprise de `flyxy` mais la documentation la traite comme une réécriture *ex nihilo*. Aucun test de caractérisation sur l'existant, aucun inventaire de dette chiffré, aucune bascule progressive, aucun plan de réversibilité. |
| **C.16** — Structures de données, algorithmes, robustesse | **Moyenne** | Haversine et filtrage (FLX-040→042), concurrence bornée et cache (FLX-047), timeouts (ENF-04), bcrypt (ENF-05), SQL paramétré (ENF-07), pagination curseur (FLX-082) | Aucune analyse de complexité écrite. Pas de coupe-circuit, pas de réessai avec attente exponentielle, pas de cloisonnement. Pas d'`EXPLAIN` sur les requêtes. Patterns de conception jamais cités. |
| **C.17** — Tester à plusieurs niveaux, conformité et non-régression | **Moyenne** | Les niveaux et la pyramide sont excellents (§10), FLX-122 « Recette finale » | Tout le volet méthode manque : partitions d'équivalence, valeurs limites, tables de décision, transitions d'états, matrice de traçabilité, cahier de recette. Le projet sait *où* tester, pas *comment concevoir* les cas. |
| **C.18** — Données massives et machine learning | **Nulle** | — | **Absente du projet.** EF-40/41 décrivent un assistant conversationnel branché sur un LLM tiers : c'est de la consommation d'API, pas une application d'analyse de données intégrant de l'apprentissage. |

### Le verdict en une phrase

Le projet est un excellent véhicule pour **C.10, C.12, C.13** — mieux que
n'importe quelle révision théorique. Il demande des ajouts ciblés pour
**C.14, C.16, C.17**, un changement de cadrage pour **C.11 et C.15**, et une
extension entière pour **C.18**.

---

## 3. Les six angles morts, et les tickets qui les comblent

Les tickets ajoutés suivent la numérotation existante et respectent la même
définition de « terminé ». Charge totale : **164 h**, soit 57 % de plus que les
290 h du projet initial. C'est le prix de la couverture complète du référentiel,
et il est élevé : le §6 en tire les conséquences.

### EPIC 11 — Reprise de l'existant et dette technique → **C.15**

C'est l'ajout le plus important, et le moins coûteux en vraie difficulté :
l'existant est déjà là, dans `../flyxy`.

> **Décision — recadrer le projet en reprise, pas en réécriture.**
> Le cahier des charges actuel parle de « réécriture complète de l'API ». C'est
> précisément la position que le référentiel attend qu'on sache critiquer. On ne
> change pas le travail à faire, on change la manière de le raconter et d'y
> arriver : l'API hexagonale devient la cible d'une bascule progressive depuis
> l'API Go/GORM/SQLite en production, et non un projet neuf posé à côté.

| Ticket | Titre | Taille | Dépend de | Notion travaillée |
|---|---|---|---|---|
| FLX-130 | Inventaire et cartographie de l'existant `flyxy` | M | 001 | Reprise d'historique, cartographie applicative |
| FLX-131 | Tests de caractérisation sur l'API `flyxy` actuelle | L | 130 | Legacy, coutures, filet avant modification |
| FLX-132 | Inventaire de dette technique et points chauds | M | 130 | Quadrant de Fowler, churn × complexité |
| FLX-133 | Bascule par figuier étrangleur derrière un reverse proxy | L | 131, 049 | Strangler fig, branche par abstraction |
| FLX-134 | Dossier de transmission et plan de réversibilité | M | 123 | Transmission à un tiers, facteur de bus, TMA |

**FLX-130** — Produire `docs/07_etat_des_lieux_existant.md` : arborescence réelle
de `../flyxy/api`, liste des endpoints exposés, schéma SQLite actuel, version de
Go, dépendances et leur fraîcheur, procédure de déploiement effective
(`git pull` + `go build` + `pm2 restart`). Lire l'historique Git : nombre de
commits, auteurs, fichiers les plus modifiés. Critère d'acceptation : un tiers
qui lit ce document sait lancer l'existant et sait ce qu'il fait.

**FLX-131** — Écrire des tests de caractérisation qui figent le comportement
observable de l'API actuelle, **y compris ses bizarreries**, sur les trois
parcours critiques : départs à proximité, inscription-connexion, fil. On ne
corrige rien à ce stade. Critère : les tests passent sur l'existant non modifié,
et serviront de référence de non-régression pour la nouvelle API.

**FLX-132** — Produire un inventaire de dette classé selon le quadrant de
Fowler (délibérée/involontaire × prudente/imprudente), avec pour chaque élément
le coût estimé du remboursement et le coût de l'intérêt. Croiser
`git log --format= --name-only | sort | uniq -c | sort -rn` avec la complexité
des fichiers pour identifier les points chauds. Critère : les trois premiers
points chauds sont nommés et chiffrés.

**FLX-133** — Placer un reverse proxy devant les deux API et détourner les
routes une par une vers la nouvelle implémentation, à mesure que les epics 4 à 7
les livrent. Critère : à tout instant, l'application mobile fonctionne, et une
route peut être rebasculée vers l'ancienne API par configuration, sans
redéploiement de code.

**FLX-134** — Produire le dossier qu'on remettrait à un prestataire qui
reprendrait la maintenance : readme opérationnel, runbook des incidents
courants, ADR, accès et rotation des secrets, jeux de données de recette,
plan de réversibilité, et la liste nominative de ce que personne d'autre ne sait.

### EPIC 12 — Méthode de test et recette → **C.17**

Le projet sait déjà *où* tester. Cet epic ajoute *comment concevoir* les cas.

| Ticket | Titre | Taille | Dépend de | Notion travaillée |
|---|---|---|---|---|
| FLX-140 | Cahier de recette et matrice de traçabilité | M | 031 | Traçabilité exigences ↔ tests, conformité |
| FLX-141 | Conception des cas par méthodes éprouvées | L | 140 | Partitions, valeurs limites, table de décision, transitions d'états |
| FLX-142 | Suite de non-régression et suite de fumée | M | 141, 032 | Non-régression, sélection, priorisation par le risque |

**FLX-140** — Produire `docs/08_cahier_de_recette.md` : un tableau par
fonctionnalité, chaque ligne au format identifiant, préconditions, jeu de
données, étapes, résultat attendu, observation. Puis la matrice de traçabilité
qui relie chaque exigence `EF-xx` et `ENF-xx` aux cas qui la couvrent. Critère :
aucune exigence `M` (Must) sans au moins un cas, et le trou de couverture est
visible d'un coup d'œil.

**FLX-141** — Appliquer explicitement les quatre techniques de conception sur
quatre exigences choisies pour leur forme :

- **EF-03** (horizon 45 minutes, 4 départs par arrêt, 5 arrêts) → partitions
  d'équivalence et **valeurs limites** : 44 min, 45 min pile, 46 min. Le cas
  d'égalité est le piège, et il faut trancher et documenter la règle.
- **EF-01** (rayon 500 m par défaut, 2 000 m maximum) → valeurs limites sur les
  bornes : 0, 1, 500, 1 999, 2 000, 2 001, négatif, non numérique.
- **EF-27** et **EF-33** (unicité du favori, un like par utilisateur et par
  objet) → **table de décision** sur les combinaisons demandeur × état × cible.
- **EF-04** (états d'un départ : à l'heure, retardé, supprimé, modifié,
  théorique) → **transitions d'états**, en testant surtout les transitions
  *invalides*.

Critère : pour chaque exigence, la technique est nommée dans le code de test et
le tableau des cas figure dans le cahier de recette.

**FLX-142** — Constituer une suite de fumée de moins de 2 minutes jouée à chaque
livraison, et une suite de non-régression complète jouée sur `main`. Documenter
la règle de sélection et de priorisation par le risque. Critère : la suite de
fumée tourne en CI sur chaque PR, la suite complète sur chaque fusion.

### EPIC 13 — Robustesse et algorithmique → **C.16**

| Ticket | Titre | Taille | Dépend de | Notion travaillée |
|---|---|---|---|---|
| FLX-150 | Note de complexité des algorithmes du domaine | S | 042 | Notation O, structures de données |
| FLX-151 | Coupe-circuit, réessai et cloisonnement sur PRIM | L | 046 | Tolérance aux pannes, idempotence |
| FLX-152 | Index, plans d'exécution et pagination mesurée | M | 082 | Index B-arbre, `EXPLAIN`, N+1 |
| FLX-153 | Patterns de conception nommés et justifiés | S | 048 | Stratégie, adaptateur, décorateur |

**FLX-150** — Produire une note d'une page qui, pour chaque algorithme du
domaine, donne la structure de données retenue, sa complexité temporelle et
spatiale, et l'alternative écartée. Au minimum : le tri des arrêts par distance,
le filtrage à 45 minutes, la sélection des 4 prochains départs par arrêt, la
recherche d'un arrêt par identifiant. Pour les 4 prochains départs, comparer
explicitement un tri complet en O(n log n) avec un tas de taille 4 en O(n log k)
et conclure. Critère : chaque complexité est écrite et justifiée, pas devinée.

**FLX-151** — Implémenter sur l'adapter PRIM : délai d'expiration (déjà prévu
par ENF-04), **réessai avec attente exponentielle et bruit aléatoire** sur les
seules erreurs transitoires, **coupe-circuit** qui s'ouvre après N échecs et
sert le cache périmé plutôt qu'une erreur, et **cloisonnement** du pool de
connexions sortantes pour qu'une lenteur de PRIM n'épuise pas les goroutines de
l'API. Critère : un test d'intégration avec un serveur PRIM simulé qui échoue
démontre chaque comportement, et le cas de dégradation gracieuse renvoie une
réponse partielle utilisable.

**FLX-152** — Pour chaque requête du fil et des favoris, lancer `EXPLAIN
(ANALYZE, BUFFERS)` avant et après index, et consigner les deux plans. Démontrer
l'absence de N+1 sur le fil (publications + commentaires + likes + indicateur
« liké par moi »). Mesurer la pagination par curseur contre une pagination par
`OFFSET` sur un jeu de 100 000 lignes. Critère : les plans sont dans le dépôt,
et le gain est chiffré.

**FLX-153** — Relire le code écrit et nommer, dans les commentaires de package,
les patterns effectivement utilisés : l'adapter de fixtures et l'adapter PRIM
derrière un même port sont une **stratégie** ; chaque adapter sortant est un
**adaptateur** ; le middleware de corrélation est un **décorateur** ; le port de
transaction (FLX-081) est proche du **patron de méthode**. Critère : aucun
pattern ajouté pour l'exercice, uniquement ceux déjà présents, nommés.

> **Décision — ne pas ajouter de pattern pour le plaisir de le citer.**
> L'un des reproches explicitement formulés par les correcteurs du bloc 3 sur un
> rendu précédent était la « complexité au-delà du nécessaire ». FLX-153 consiste
> donc à *nommer* ce qui existe, pas à *introduire* ce qui manquerait. Savoir
> dire pourquoi on n'a pas mis de pattern vaut autant que savoir en placer un.

### EPIC 14 — Suivi des demandes et maintenance → **C.11**

Cet epic ne produit presque pas de code. Il met en place le cadre qui manque, et
c'est exactement ce que la compétence évalue.

| Ticket | Titre | Taille | Dépend de | Notion travaillée |
|---|---|---|---|---|
| FLX-160 | Porter le backlog dans un outil et définir le workflow de ticket | S | 002 | Ticketing, cycle de vie, gravité vs priorité |
| FLX-161 | Journal des anomalies typées et métriques DORA | M | 160, 035 | Corrective / évolutive / adaptative, MTTR, DORA |

**FLX-160** — Porter les 98 tickets dans GitHub Projects ou Jira. Définir et
documenter : le cycle de vie d'un ticket (*nouveau → qualifié → affecté → en
cours → résolu → vérifié → clos*, plus *rejeté* et *non reproductible*), les
champs obligatoires, l'échelle de **gravité** (bloquant, majeur, mineur,
cosmétique) et l'échelle de **priorité**, distinctes, avec la formule
priorité = impact × urgence. Critère : le workflow est écrit dans
`CONTRIBUTING.md` et appliqué sur un premier ticket.

**FLX-161** — Tenir, à partir de la première bascule de FLX-133, un journal des
anomalies dans lequel **chaque entrée porte son type de maintenance** :
corrective, évolutive, adaptative ou préventive. Trois exemples que ce projet
produira certainement :

- la montée de Go 1.27 ou d'une image de base → **adaptative** ;
- un changement de format dans une réponse PRIM qui casse le parsing →
  **adaptative**, pas corrective, et c'est la confusion la plus pénalisée ;
- un arrondi faux sur le temps d'attente → **corrective**.

Puis calculer mensuellement les quatre indicateurs DORA : fréquence de
déploiement, délai de mise en production d'un changement, taux d'échec des
changements, délai de rétablissement. Critère : trois mois de journal et une
première série de quatre indicateurs chiffrés.

### EPIC 15 — Formalisation de l'architecture → **C.14**

Le fond est déjà écrit dans les docs 01 et 02. Cet epic lui donne la forme que
le référentiel attend et que l'examen interroge.

| Ticket | Titre | Taille | Dépend de | Notion travaillée |
|---|---|---|---|---|
| FLX-170 | Attributs qualité ISO/IEC 25010 et scénarios de qualité | M | — | ISO 25010, scénario en 6 éléments |
| FLX-171 | Convertir les encadrés Décision en fichiers ADR | S | 170 | ADR, traçabilité des décisions |
| FLX-172 | Nommer et compléter les vues C4 | S | 170 | C4, 4+1 de Kruchten |
| FLX-173 | Évaluation ATAM de l'architecture cible | M | 170, 172 | ATAM, points de sensibilité, compromis |

**FLX-170** — Reprendre la table ENF-01→15 du cahier des charges et lui ajouter
une colonne **attribut ISO/IEC 25010** : performance, fiabilité, sécurité,
maintenabilité, portabilité, compatibilité, utilisabilité, adéquation
fonctionnelle. Puis rédiger **quatre scénarios de qualité** en six éléments
(source, stimulus, artefact, environnement, réponse, mesure) sur les exigences
les plus structurantes : ENF-01 (performance), ENF-03 (résilience de PRIM),
ENF-09 (portabilité), ENF-12 (maintenabilité du domaine). Critère : chaque
scénario est testable, et au moins deux sont effectivement vérifiés par un test
automatisé.

**FLX-171** — Créer `docs/adr/` et y transformer chaque encadré **Décision**
existant en fichier numéroté, au format titre, statut, contexte, décision,
conséquences positives, conséquences négatives, alternatives écartées. Les
décisions déjà prises à convertir : pas d'ORM, ajout d'une couche Repository
côté mobile, recadrage en reprise plutôt qu'en réécriture, Docker Compose
plutôt que Kubernetes, PostgreSQL plutôt que SQLite. Critère : un ADR par
décision, et chaque ADR nomme l'alternative écartée **et son coût**.

**FLX-172** — Annoter les diagrammes Mermaid existants de leur niveau C4 :
le diagramme §1.1 de la conception technique est une **vue de conteneurs**
(niveau 2). Ajouter la **vue de contexte** (niveau 1) qui manque : le système
dans une boîte, l'utilisateur, PRIM, le service de médias, le service IA.
Critère : les deux niveaux existent, titrés, avec le protocole porté sur chaque
flèche.

**FLX-173** — Confronter l'architecture cible aux quatre scénarios de FLX-170 et
produire la liste des **points de sensibilité** (une décision dont dépend un
attribut), des **compromis** (une décision qui améliore un attribut en dégradant
un autre) et des **risques**. Exemple de compromis à traiter : le cache du
référentiel d'arrêts (FLX-047) améliore la performance et dégrade la fraîcheur.
Critère : au moins trois compromis nommés, chacun avec la position retenue et sa
justification.

### EPIC 16 — Analyse d'usage et apprentissage → **C.18**

C'est l'extension la plus lourde, et la seule qui sorte du périmètre fonctionnel
figé au §4.2 du cahier des charges. Elle est indispensable : C.18 est au
référentiel du bloc 4 et le projet ne la touche pas.

L'énoncé officiel de la compétence parle de **« faire émerger des tendances
d'usage »**. Flyxy produit exactement la matière nécessaire : des consultations
d'arrêts, des recherches, des favoris, un fil. Le sujet s'écrit tout seul.

> **Décision — élargir le périmètre uniquement ici, et de façon isolée.**
> Cet epic ajoute un service distinct, branché en lecture sur les événements
> d'usage, sans modifier le domaine ni les endpoints existants. Si le temps
> manque, il peut être abandonné sans rien casser. C'est la contrepartie de
> l'entorse au périmètre figé.

| Ticket | Titre | Taille | Dépend de | Notion travaillée |
|---|---|---|---|---|
| FLX-180 | Collecte d'événements d'usage anonymisés | M | 112, 120 | Minimisation, pseudonymisation, RGPD |
| FLX-181 | Entrepôt analytique et organisation en médailles | L | 180 | Parquet, bronze-argent-or, ETL/ELT, Airflow |
| FLX-182 | Partitionnement des profils d'usage | L | 181 | Non supervisé, k-moyennes, silhouette, ACP |
| FLX-183 | Prévision des pics de fréquentation par arrêt | L | 181 | Série temporelle, découpage chronologique |
| FLX-184 | Mise en service du modèle et surveillance de la dérive | M | 182, 183 | MLOps, DVC/MLflow, dérive, réentraînement |
| FLX-185 | AIPD, article 22 et explicabilité | M | 184 | RGPD, IA responsable, SHAP/LIME |

**FLX-180** — Publier un événement d'usage à chaque consultation d'arrêt,
recherche et ajout de favori. **Contrainte absolue, qui est le cœur de
l'apprentissage ici** : la position GPS n'est jamais persistée (ENF-15), donc
l'événement porte l'identifiant d'arrêt, pas des coordonnées ; l'utilisateur est
pseudonymisé par un identifiant dédié, rotatif, non réversible vers le compte.
Critère : un test démontre qu'aucune coordonnée ni identifiant de compte ne
figure dans le flux d'événements.

**FLX-181** — Déverser les événements en **Parquet** partitionné par jour sur un
stockage objet local (MinIO en conteneur), organisé en **bronze** (brut),
**argent** (nettoyé, conformé) et **or** (agrégats prêts à l'usage).
Orchestration par un traitement nocturne. Critère : une requête analytique sur
trois mois d'événements répond en moins de 5 secondes, et la différence de coût
avec un parcours de la base transactionnelle est mesurée.

> **Décision — pas de Spark.**
> Quelques millions d'événements se traitent en Python ou en DuckDB sur une seule
> machine. Déployer Spark ici serait exactement la complexité inutile que les
> correcteurs sanctionnent. Le ticket consiste à **savoir dire pourquoi on ne
> déploie pas Spark**, et à quel volume la réponse changerait. Cette phrase est
> plus difficile à écrire que l'installation de Spark, et vaut davantage.

**FLX-182** — Faire émerger des profils d'usage par **k-moyennes** sur des
vecteurs de comportement (modes consultés, plages horaires, nombre d'arrêts
distincts, régularité). Choisir k par le **score de silhouette** et la méthode du
coude, et non au hasard. Visualiser par **ACP** en deux dimensions. Critère : les
profils obtenus sont décrits en français en une phrase chacun, et le choix de k
est justifié par une courbe.

**FLX-183** — Prédire la fréquentation par arrêt et par créneau horaire à
J+1. **Le point méthodologique du ticket** : le découpage apprentissage /
validation / test doit être **chronologique**, jamais aléatoire, sinon le modèle
prédit le passé à l'aide du futur. Caractéristiques candidates : historique
récent, jour de la semaine, heure, mode, vacances scolaires. Modèle de référence
interprétable (régression) puis gradient boosting. Critère : le RMSE du modèle
est comparé à celui d'une prévision naïve « même valeur que la semaine
dernière », et l'améliore.

**FLX-184** — Versionner les données et les modèles, enregistrer les exécutions,
publier le modèle derrière un endpoint, et surveiller la **dérive des données**
et la **dérive du concept**. Définir la règle de réentraînement. Critère : une
dérive simulée déclenche une alerte.

**FLX-185** — Produire l'analyse d'impact relative à la protection des données,
la base légale, la durée de conservation, et le positionnement au regard de
l'**article 22 du RGPD** : la prévision alimente un affichage, elle ne prend
aucune décision à effet significatif sur une personne. Ajouter l'explicabilité
des prédictions par importance des caractéristiques. Critère : le document tient
en deux pages et tranche explicitement sur l'article 22.

---

## 4. Le protocole de coaching

C'est la partie opérationnelle. Elle répond à la question « comment on
travaille ensemble sur ce projet ».

### 4.1 Le cycle d'un ticket, en quatre temps

Pour chaque ticket, dans cet ordre, sans sauter le premier :

1. **Tu écris avant de coder.** Trois à cinq phrases qui répondent à : quelle
   contrainte du cahier des charges ce ticket sert, quelle décision je prends,
   pourquoi, et quelle alternative j'écarte et à quel coût. C'est l'étape qui
   travaille la rédaction, et c'est celle que tes correcteurs ont trouvée
   absente de tes rendus.
2. **Tu codes.** Je ne code pas à ta place sur les tickets marqués
   d'apprentissage dominant. Je relis, je questionne, je te montre l'écart avec
   l'état de l'art.
3. **Je t'interroge.** Trois questions de type examen sur la notion du ticket,
   auxquelles tu réponds à l'oral ou à l'écrit, sans rouvrir la documentation.
4. **Tu consignes.** La décision rejoint son ADR, le cas de test rejoint le
   cahier de recette, l'anomalie rencontrée rejoint le journal typé.

### 4.2 La fiche de fin d'epic

À la fin de chaque epic, tu rédiges **une fiche de deux pages maximum, au format
de l'épreuve écrite**. C'est le livrable qui convertit le travail de projet en
matière d'examen, et c'est le seul qui compte pour la certification.

Le plan imposé, toujours le même :

1. La contrainte, reformulée en citant le cahier des charges.
2. La décision, annoncée en une phrase affirmative, sans conditionnel.
3. La justification, rattachée à un attribut qualité nommé.
4. L'alternative écartée, et son coût.
5. Le schéma, titré et légendé.
6. La mesure : le chiffre qui prouve que ça marche.

À la fin du projet, ces fiches forment un dossier qui couvre les 9 compétences
avec des exemples vécus et chiffrés. C'est la matière de la soutenance de mars
2027, et c'est infiniment plus solide qu'un portfolio théorique.

### 4.3 Les trois règles que je ferai respecter

- **Jamais une solution plus lourde que le problème.** Ce projet est mené seul,
  sur une instance, pour un usage d'apprentissage. Chaque fois que tu proposeras
  Kubernetes, Spark, Redis ou des microservices, je te demanderai l'exigence
  chiffrée qui le justifie. Si elle n'existe pas, on écrit pourquoi on ne le fait
  pas — et cette phrase vaut des points.
- **Pas de ticket métier avant la fin de l'epic 3.** La règle est déjà dans ta
  feuille de route et elle est juste.
- **Rien n'est terminé sans sa phrase écrite.** Un ticket dont le code marche
  mais dont la décision n'est pas rédigée n'est pas terminé.

---

## 5. Ordre de passage recommandé

Deux ordres possibles, selon l'objectif.

### 5.1 Si l'objectif est le produit

L'ordre de la feuille de route actuelle, inchangé, avec les epics ajoutés
insérés au plus naturel : FLX-130 et FLX-132 dès l'amorçage, l'epic 15 en
parallèle de l'epic 2, l'epic 12 avec l'epic 3, l'epic 13 avec l'epic 4,
l'epic 14 à la première bascule, l'epic 16 en toute fin.

### 5.2 Si l'objectif est la couverture du référentiel

Un ordre différent, qui touche chaque compétence le plus tôt possible, au prix
d'un produit moins vite utilisable. Ce tableau **omet volontairement les epics 5
à 8** (comptes, favoris, communauté, mobile, soit 140 h) : ils n'apportent aucune
compétence que les autres epics ne couvrent déjà, et sont donc repoussés après
la couverture du référentiel.

| Ordre | Tickets | Compétence atteinte | Charge |
|---|---|---|---|
| 1 | FLX-001→003, FLX-130, FLX-132 | C.15 amorcée | 12 h |
| 2 | FLX-170→173 | **C.14 couverte** | 14 h |
| 3 | FLX-010→018 | C.13 amorcée | 30 h |
| 4 | FLX-020→025 | C.10 amorcée | 20 h |
| 5 | FLX-030→035, FLX-140→142 | **C.12 et C.17 couvertes** | 40 h |
| 6 | FLX-040→050, FLX-150→153 | **C.10 et C.16 couvertes** | 62 h |
| 7 | FLX-131, FLX-133, FLX-134 | **C.15 couverte** | 40 h |
| 8 | FLX-160, FLX-161 | **C.11 couverte** | 10 h |
| 9 | FLX-110→123 | **C.13 couverte** | 37 h |
| 10 | FLX-180→185 | **C.18 couverte** | 60 h |

Les compétences du bloc 4 les plus rentables arrivent tôt : **l'epic 15 coûte
14 h et couvre C.14 à lui seul**, parce que le fond est déjà écrit dans tes docs.

---

## 6. Ce que ce projet ne fera pas

Deux limites à assumer, plutôt qu'à découvrir en cours de route.

**Le projet ne remplace pas la révision pour l'écrit surveillé.** Avec les
ajouts de ce document, le total passe de 290 h à **454 h**, soit environ 14 mois
à 8 h par semaine, ou 7 mois à 15 h. L'épreuve écrite des blocs 3 et 4 arrive bien avant. Le projet
est le véhicule de la **soutenance de mars 2027** et du portfolio, pas celui
d'un écrit à court terme.

**C.18 restera la compétence la plus fragile**, même avec l'epic 16, parce que
60 h d'apprentissage automatique appliqué ne valent pas une formation en science
des données. L'objectif réaliste est de savoir concevoir et justifier une chaîne
d'analyse, nommer les algorithmes, choisir les bonnes métriques et raisonner sur
le déséquilibre des classes — ce que le référentiel demande — et non de produire
un modèle de niveau industriel.

---

## 7. Récapitulatif des tickets ajoutés

| Epic | Objet | Tickets | Nombre | Charge | Compétence |
|---|---|---|---|---|---|
| **11** | Reprise de l'existant et dette | FLX-130 → 134 | 5 | 40 h | C.15 |
| **12** | Méthode de test et recette | FLX-140 → 142 | 3 | 22 h | C.17 |
| **13** | Robustesse et algorithmique | FLX-150 → 153 | 4 | 18 h | C.16 |
| **14** | Suivi des demandes et maintenance | FLX-160 → 161 | 2 | 10 h | C.11 |
| **15** | Formalisation de l'architecture | FLX-170 → 173 | 4 | 14 h | C.14 |
| **16** | Analyse d'usage et apprentissage | FLX-180 → 185 | 6 | 60 h | C.18 |
| | **Total ajouté** | | **24** | **164 h** | |
| | **Total projet** | | **98** | **454 h** | |

### Couverture après ajouts

| Compétence | Avant | Après |
|---|---|---|
| C.10 — Domaine et composants externes | Forte | Forte |
| C.11 — Suivi des demandes | Faible | **Forte** |
| C.12 — Build et tests automatisés | Forte | Forte |
| C.13 — Industrialisation | Forte | Forte |
| C.14 — Architecture et attributs qualité | Moyenne | **Forte** |
| C.15 — Évolution de l'existant | Faible | **Forte** |
| C.16 — Algorithmes et robustesse | Moyenne | **Forte** |
| C.17 — Tests à plusieurs niveaux | Moyenne | **Forte** |
| C.18 — Données massives et ML | Nulle | **Moyenne** |

---

## 8. Prochaine action

**FLX-170**, et non FLX-001. Quatorze heures, aucune ligne de code, et C.14 est
couverte — parce que le dossier d'architecture est déjà écrit dans tes documents
01 et 02 : il ne lui manque que le vocabulaire du référentiel. C'est le meilleur
rapport points sur heures de tout le projet.

Puis FLX-001 et l'ordre normal.
