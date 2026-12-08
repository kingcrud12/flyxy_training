# Idées en attente

Ce fichier est un **sas**, pas une feuille de route : on y dépose les idées qui
surgissent en cours d'implémentation pour ne pas les coder sur le moment et
faire dériver le ticket en cours. Rien ici n'est engagé, ni priorisé, ni promis.

Une idée ne quitte ce fichier que dans un sens : soit elle devient un ticket
dans la [feuille de route](docs/05_feuille_de_route.md), soit elle passe en
« écartée » avec la raison. Les tickets réels sont dans `docs/`, jamais ici.

**Format d'une entrée :** date · idée en une phrase · d'où elle vient.

---

## À trancher

| Date | Idée | Déclencheur |
|---|---|---|
| 2026-12-08 | Rendre `make env` paramétrable (`make env dir=client_mobile`) au lieu de viser `server/` en dur | FLX-003. À trancher au lot L8 : la conception ne prévoit aucun `client_mobile/.env.example`, et en Flutter la voie canonique est `--dart-define`, un `.env` embarqué dans un bundle mobile étant lisible de tous |

## Devenues des tickets

| Date | Idée | Ticket |
|---|---|---|
| — | — | — |

## Écartées

| Date | Idée | Raison |
|---|---|---|
| — | — | — |
