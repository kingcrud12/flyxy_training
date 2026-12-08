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

# Identifiants de développement, alignés sur server/.env.example.
# Surchargeables : make psql DB_USER=autre
DB_USER := flyxy
DB_NAME := flyxy

# Dossier des migrations, monté dans le service `migrate`
MIGRATIONS_DIR := server/migrations

.PHONY: help up down reset migrate-up migrate-down migration seed \
        test test-integration lint psql env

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

migrate-up: ## Applique toutes les migrations en attente
	$(COMPOSE) run --rm migrate up

migrate-down: ## Annule la dernière migration appliquée
	$(COMPOSE) run --rm migrate down 1

migration: ## Crée une paire de fichiers de migration — usage : make migration name=add_x
	@if [ -z "$(name)" ]; then \
		echo "Erreur : il manque le nom. Usage : make migration name=add_favorites"; \
		exit 1; \
	fi
	$(COMPOSE) run --rm migrate create -ext sql -dir /migrations -seq $(name)
	@echo "Créé dans $(MIGRATIONS_DIR)/ : paire .up.sql / .down.sql"

seed: ## Charge le jeu de données de démonstration
	$(COMPOSE) run --rm migrate -path /migrations/seed up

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
