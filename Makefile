SHELL := /bin/bash
.DEFAULT_GOAL := help
DC := docker compose

.PHONY: play help build up down restart logs status dbshell backup reset
help:
	@echo "rathena-server: local Ragnarok Online (rAthena) environment"
	@echo "  make play     Start server, set up Wine + client, launch the game"
	@echo "  make build    Build the server image (uses PACKETVER/RENEWAL from .env)"
	@echo "  make up       Start MariaDB + login/char/map servers"
	@echo "  make down     Stop (keeps database)"
	@echo "  make restart  Restart the game server only"
	@echo "  make logs     Follow server logs"
	@echo "  make status   Show containers"
	@echo "  make dbshell  MariaDB shell"
	@echo "  make backup   Dump databases to backups/db/"
	@echo "  make reset    DESTROY database volume (CONFIRM=yes)"
play:
	@./scripts/play.sh
build:
	$(DC) build server
up:
	$(DC) up -d --build
down:
	$(DC) down
restart:
	$(DC) restart server
logs:
	$(DC) logs -f --tail=100 server
status:
	$(DC) ps
dbshell:
	$(DC) exec db mariadb -uroot -p$${RA_DB_ROOT_PASSWORD:-root}
backup:
	@umask 077; mkdir -p backups/db
	@umask 077; $(DC) exec -T db mariadb-dump -uroot -p$${RA_DB_ROOT_PASSWORD:-root} --databases $${RA_DB_NAME:-ragnarok} $${RA_DB_LOG_NAME:-ragnarok_logs} > backups/db/ragnarok-$$(date +%Y%m%d-%H%M%S).sql
reset:
	@[ "$(CONFIRM)" = "yes" ] || { echo "Run: make reset CONFIRM=yes"; exit 1; }
	$(DC) down -v
