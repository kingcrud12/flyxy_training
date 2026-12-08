// Package config lit et valide la configuration depuis l'environnement.
//
// La validation a lieu au démarrage : une configuration incomplète fait
// échouer le processus immédiatement, avec un message qui nomme la variable
// fautive — jamais un panic tardif en pleine requête (§7 de la conception).
package config

import (
	"errors"
	"fmt"
	"os"
	"strings"
)

// Config porte la configuration validée de l'application.
type Config struct {
	AppEnv      string
	LogLevel    string
	HTTPPort    string
	DatabaseURL string
	JWTSecret   string
	PrimMode    string
	PrimAPIKey  string
}

// jwtSecretMinLen est imposé par le §7 : une clé plus courte est refusée.
const jwtSecretMinLen = 32

// Load lit l'environnement et renvoie une configuration validée.
//
// Toutes les erreurs sont rassemblées avant d'être renvoyées : un démarrage
// mal configuré signale tout ce qui manque en une fois, et non la première
// variable fautive seulement.
func Load() (*Config, error) {
	cfg := &Config{
		AppEnv:      env("APP_ENV", "development"),
		LogLevel:    env("LOG_LEVEL", "info"),
		HTTPPort:    env("HTTP_PORT", "8080"),
		DatabaseURL: os.Getenv("DATABASE_URL"),
		JWTSecret:   os.Getenv("JWT_SECRET"),
		PrimMode:    env("PRIM_MODE", "live"),
		PrimAPIKey:  os.Getenv("PRIM_API_KEY"),
	}

	var problems []error

	if cfg.DatabaseURL == "" {
		problems = append(problems, errors.New(
			"DATABASE_URL est obligatoire (ex. postgres://flyxy:flyxy@db:5432/flyxy?sslmode=disable)"))
	}

	switch {
	case cfg.JWTSecret == "":
		problems = append(problems, errors.New(
			"JWT_SECRET est obligatoire (32 octets minimum ; générer avec: openssl rand -base64 48)"))
	case len(cfg.JWTSecret) < jwtSecretMinLen:
		problems = append(problems, fmt.Errorf(
			"JWT_SECRET fait %d octets, le minimum est %d",
			len(cfg.JWTSecret), jwtSecretMinLen))
	}

	if cfg.PrimMode != "live" && cfg.PrimMode != "fixtures" {
		problems = append(problems, fmt.Errorf(
			`PRIM_MODE vaut %q, les valeurs admises sont "live" et "fixtures"`, cfg.PrimMode))
	}

	if cfg.PrimMode == "live" && cfg.PrimAPIKey == "" {
		problems = append(problems, errors.New(
			"PRIM_API_KEY est obligatoire quand PRIM_MODE=live"))
	}

	if len(problems) > 0 {
		return nil, fmt.Errorf("configuration invalide :\n  - %s",
			strings.Join(messages(problems), "\n  - "))
	}

	return cfg, nil
}

func env(key, fallback string) string {
	if v := os.Getenv(key); v != "" {
		return v
	}
	return fallback
}

func messages(errs []error) []string {
	out := make([]string, 0, len(errs))
	for _, err := range errs {
		out = append(out, err.Error())
	}
	return out
}
