# syntax=docker/dockerfile:1

# ---------------------------------------------------------------------------
# Image de production de l'API Flyxy Training (§8.1 de la conception).
#
# Multi-stage : l'étape `builder` contient la chaîne de compilation Go, l'image
# finale ne contient que le binaire et les migrations. Aucun compilateur,
# aucun shell, aucun gestionnaire de paquets dans ce qui est livré.
#
#   docker build -t flyxy-api server/
#
# Pour le développement avec rechargement à chaud, voir Dockerfile.dev (FLX-011).
# ---------------------------------------------------------------------------


# --- Étape de build --------------------------------------------------------
FROM golang:1.27-alpine AS builder

WORKDIR /src

# Les dépendances sont copiées et téléchargées AVANT le code source : cette
# couche reste en cache tant que go.mod / go.sum ne changent pas, donc modifier
# un fichier Go ne retélécharge rien.
COPY go.mod go.sum ./
RUN go mod download

# Le code source ensuite : c'est lui qui change le plus souvent, donc il
# invalide la couche la plus tardive possible.
COPY . .

# CGO_ENABLED=0  : binaire statique, indispensable pour une image distroless
#                  `static` qui ne contient aucune bibliothèque C.
# -trimpath      : retire les chemins de la machine de build du binaire —
#                  build reproductible et aucune fuite d'arborescence locale.
# -ldflags="-s -w" : retire la table des symboles et les infos de debug.
RUN CGO_ENABLED=0 go build \
        -trimpath \
        -ldflags="-s -w" \
        -o /out/api \
        ./cmd/api


# --- Image finale ----------------------------------------------------------
# distroless/static : ni shell, ni apk, ni coreutils. Un attaquant qui obtient
# une exécution de code n'y trouve aucun outil. Le tag `nonroot` fournit
# l'utilisateur 65532.
FROM gcr.io/distroless/static-debian12:nonroot

# Le binaire.
COPY --from=builder /out/api /api

# Les migrations : la même image sert au job de migration (§8.2), ce qui
# garantit que le binaire et le schéma qu'il attend sont versionnés ensemble.
COPY --from=builder /src/migrations /migrations

USER nonroot:nonroot

EXPOSE 8080

ENTRYPOINT ["/api"]
