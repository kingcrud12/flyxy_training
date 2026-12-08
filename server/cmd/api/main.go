package main

import (
	"context"
	"fmt"
	"os"
	"os/signal"
	"syscall"

	"github.com/kingcrud12/flyxy_training/server/internal/config"
)

func main() {
	if err := run(); err != nil {
		fmt.Fprintf(os.Stderr, "flyxy-api: %v\n", err)
		os.Exit(1)
	}
}

func run() error {
	cfg, err := config.Load()
	if err != nil {
		return err
	}

	fmt.Printf("flyxy-api: configuration valide (env=%s, port=%s, prim=%s)\n",
		cfg.AppEnv, cfg.HTTPPort, cfg.PrimMode)
	fmt.Println("flyxy-api: serveur HTTP non implémenté (voir FLX-020).")

	ctx, stop := signal.NotifyContext(context.Background(),
		syscall.SIGINT, syscall.SIGTERM)
	defer stop()

	fmt.Println("flyxy-api: en attente — Ctrl+C pour arrêter")
	<-ctx.Done()
	fmt.Println("flyxy-api: arrêt demandé, au revoir")
	return nil
}
