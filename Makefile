# Makefile — Flyxy Training
#
# Surcouche mémorisable aux commandes Docker, Go et migrate (§8.3 de la
# conception technique). `make help` liste les cibles disponibles.
#
# Note : les cibles qui dépendent de docker-compose.yml, de server/ ou des
# migrations échouent tant que le lot L1 n'est pas réalisé. C'est attendu :
# le vocabulaire des commandes est figé avant son implémentation.

.DEFAULT_GOAL := help

# --- Configuration ---------------------------------------------------------

ENV_FILE    := server/.env
ENV_EXAMPLE := server/.env.example

# Compose lit les variables depuis server/.env (POSTGRES_USER, etc.).
COMPOSE     := docker compose --env-file $(ENV_FILE)

# Identifiants lus depuis server/.env, qui n'est pas versionné : aucun
# identifiant n'est écrit dans ce fichier. Les redéclarer ici créerait une
# seconde source de vérité — changer le mot de passe dans server/.env ferait
# alors échouer les cibles de migration sans raison visible.
#
# `?=` plutôt que `:=` : la valeur reste surchargeable à l'appel,
# par exemple `make psql DB_USER=postgres`.
DB_USER     ?= $(shell sed -n 's/^POSTGRES_USER=//p'     $(ENV_FILE) 2>/dev/null)
DB_PASSWORD ?= $(shell sed -n 's/^POSTGRES_PASSWORD=//p' $(ENV_FILE) 2>/dev/null)
DB_NAME     ?= $(shell sed -n 's/^POSTGRES_DB=//p'       $(ENV_FILE) 2>/dev/null)

# Dossier des migrations, monté dans le service `migrate`
MIGRATIONS_DIR := server/migrations

.PHONY: help up down reset migrate-up migrate-down migrate-version migration \
        seed test test-integration lint psql env

# --- Aide ------------------------------------------------------------------

help: ## Affiche cette aide
	@echo "Flyxy Training — cibles disponibles :"
	@echo ""
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) \
		| awk 'BEGIN {FS = ":.*?## "}; {printf "  \033[36m%-18s\033[0m %s\n", $$1, $$2}'
	@echo ""

# --- Environnement ---------------------------------------------------------

env: ## Crée server/.env depuis le modèle, s'il n'existe pas déjà
	@if [ -f $(ENV_FILE) ]; then \
		echo "$(ENV_FILE) existe déjà, rien à faire."; \
	else \
		cp $(ENV_EXAMPLE) $(ENV_FILE); \
		echo "$(ENV_FILE) créé depuis $(ENV_EXAMPLE)."; \
		echo "Renseigne PRIM_API_KEY si tu passes PRIM_MODE=live."; \
	fi

# --- Composition Docker ----------------------------------------------------

up: $(ENV_FILE) ## Démarre la composition complète (db, migrate, api)
	$(COMPOSE) up --build

# Garde : les cibles Compose ont besoin de server/.env. S'il manque, on le crée
# plutôt que de laisser Compose échouer sur un fichier introuvable.
$(ENV_FILE):
	@$(MAKE) --no-print-directory env

down: ## Arrête la composition, conserve les volumes
	$(COMPOSE) down

reset: ## Arrête et SUPPRIME le volume de base — toutes les données sont perdues
	@printf "Supprimer le volume de base ? Les données seront perdues [y/N] " \
		&& read ans && [ "$$ans" = "y" ] || (echo "Annulé." && exit 1)
	$(COMPOSE) down --volumes

# --- Migrations ------------------------------------------------------------

# Les cibles ci-dessous redéfinissent la commande du service avec --entrypoint :
# sans cela l'argument s'ajouterait au `command` déjà déclaré dans le Compose,
# et golang-migrate recevrait « up up ».
#
# L'URL de connexion n'est écrite nulle part ici : elle est assemblée dans le
# conteneur, à l'exécution, depuis les variables que Compose y injecte déjà
# (POSTGRES_*, issues de server/.env). Aucune chaîne de connexion, même
# construite, n'apparaît dans un fichier versionné.
#
# `sh -c` est nécessaire pour que l'expansion ait lieu dans le conteneur et
# non sur la machine, où ces variables n'existent pas.
MIGRATE_IN_CONTAINER = $(COMPOSE) run --rm --entrypoint sh migrate -c \
	'migrate -path=/migrations \
	 -database="postgres://$$POSTGRES_USER:$$POSTGRES_PASSWORD@db:5432/$$POSTGRES_DB?sslmode=disable" \
	 $(1)'

migrate-up: $(ENV_FILE) ## Applique toutes les migrations en attente
	$(call MIGRATE_IN_CONTAINER,-verbose up)

migrate-down: $(ENV_FILE) ## Annule la dernière migration appliquée
	$(call MIGRATE_IN_CONTAINER,-verbose down 1)

migrate-version: $(ENV_FILE) ## Affiche la version de schéma actuellement appliquée
	$(call MIGRATE_IN_CONTAINER,version)

# Le montage du service est en lecture seule : la création passe par un
# montage dédié en écriture, et --user aligne l'appartenance des fichiers sur
# l'utilisateur de l'hôte — sinon ils appartiendraient à root.
migration: $(ENV_FILE) ## Crée une paire de fichiers de migration — usage : make migration name=add_x
	@if [ -z "$(name)" ]; then \
		echo "Erreur : il manque le nom. Usage : make migration name=add_favorites"; \
		exit 1; \
	fi
	$(COMPOSE) run --rm --no-deps \
		--user "$(shell id -u):$(shell id -g)" \
		--volume "$(CURDIR)/$(MIGRATIONS_DIR):/out" \
		--entrypoint migrate migrate \
		create -ext sql -dir /out -seq $(name)
	@echo "Créé dans $(MIGRATIONS_DIR)/ : paire .up.sql / .down.sql"

seed: $(ENV_FILE) ## Charge le jeu de données de démonstration
	@echo "Le jeu de données de développement arrive au FLX-015."
	@exit 1

# --- Tests et qualité ------------------------------------------------------

test: ## Tests unitaires (domaine et cas d'usage)
	cd server && go test ./... -short -race -cover

test-integration: ## Tests d'intégration sur une base éphémère
	cd server && go test ./... -run Integration -race -count=1

lint: ## gofmt, go vet et golangci-lint
	cd server && gofmt -l . | tee /dev/stderr | (! read)
	cd server && go vet ./...
	cd server && golangci-lint run

# --- Base de données -------------------------------------------------------

psql: ## Ouvre un shell SQL dans le conteneur de base
	$(COMPOSE) exec db psql -U $(DB_USER) -d $(DB_NAME)
