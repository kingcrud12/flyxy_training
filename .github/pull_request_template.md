## Ticket

<!-- Numéro et titre, ex : FLX-042 — Filtrer les départs au-delà de 45 min.
     Un ticket par PR. Le ticket est dans docs/05_feuille_de_route.md. -->

FLX-

## Ce qui change

<!-- Deux ou trois phrases, au présent. Ce qu'un tiers doit comprendre sans
     lire le diff : quel comportement est nouveau, modifié ou supprimé.
     Le "pourquoi" va ici ; le diff dit déjà le "quoi". -->

## Comment ça a été vérifié

<!-- Les gestes réellement faits, pas l'intention. Commandes, requêtes,
     écrans parcourus, avec le résultat observé. -->

- [ ] Vérifié à la main — comment :
- [ ] Tests automatisés ajoutés ou mis à jour — lesquels :
- [ ] Aucune vérification manuelle possible (documentation seule, outillage)

```
# commandes jouées et sortie significative
```

## Critères d'acceptation du ticket

<!-- Recopier ici les critères du ticket, un par ligne, et cocher ceux
     qui sont vérifiés. S'ils ne le sont pas tous, la PR reste en brouillon. -->

- [ ]
- [ ]

## Definition of Done

<!-- Cocher après vérification, pas par principe. Une case cochée à tort
     est pire qu'une case vide : elle ment à ta relecture future. -->

- [ ] 1. Le code compile et `make lint` ne renvoie rien
- [ ] 2. Les critères d'acceptation sont tous vérifiés, à la main au moins une fois
- [ ] 3. Les tests prévus par le ticket existent et passent
- [ ] 4. La CI est verte sur la branche
- [ ] 5. Aucun secret, aucune clé, aucun `.env` ajouté au dépôt
- [ ] 6. Si une décision de la documentation change, la doc est mise à jour **dans cette PR**

## Documentation touchée

<!-- Laisser vide si aucune. Sinon, lister les fichiers de docs/ modifiés
     et ce qui y change. Voir le §8 de CONTRIBUTING.md. -->

## Points ouverts

<!-- Ce qui reste en suspens : un choix dont tu n'es pas sûr, un contournement
     temporaire, un blocage de plus de 2 h, une dette assumée.
     Écris-le ici plutôt que de le laisser dans ta tête. -->

---

<!-- Avant de fusionner : relire l'onglet "Files changed" en entier.
     Fusion en squash, puis supprimer la branche et cocher le ticket. -->
