#!/bin/bash
#
# Wgrywa dane testowe (database/seed/dev_seed.sql) do bazy w Dockerze.
#
# Uzycie (z dowolnego folderu w projekcie):
#   sudo ./build/scripts/dev/seed-db.sh        # zapyta o potwierdzenie
#   sudo ./build/scripts/dev/seed-db.sh -y     # bez pytania
#
# UWAGA: skrypt CZYSCI wszystkie tabele aplikacji przed wstawieniem danych.
# Kontener "db" musi juz dzialac (docker compose up).

set -euo pipefail

# Sciezki liczone wzgledem polozenia skryptu, a nie folderu, w ktorym jestes
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/../../.." && pwd)"
COMPOSE_DIR="$PROJECT_ROOT/build/docker"
SEED_FILE="$PROJECT_ROOT/database/seed/dev_seed.sql"

if [[ ! -f "$SEED_FILE" ]]; then
    echo "Nie znaleziono pliku z danymi: $SEED_FILE" >&2
    exit 1
fi

cd "$COMPOSE_DIR"

if [[ -z "$(docker compose ps --status running -q db)" ]]; then
    echo "Kontener z baza nie dziala. Uruchom najpierw:" >&2
    echo "  cd build/docker && docker compose up" >&2
    exit 1
fi

if [[ "${1:-}" != "-y" ]]; then
    read -r -p "To usunie WSZYSTKIE dane z tabel aplikacji i wstawi dane testowe. Kontynuowac? [t/N] " odp
    if [[ "$odp" != "t" && "$odp" != "T" ]]; then
        echo "Przerwano."
        exit 0
    fi
fi

docker compose exec -T db psql -U dev -d dev_db -v ON_ERROR_STOP=1 -q < "$SEED_FILE" > /dev/null

echo "Dane testowe wgrane. Haslo dla kont testowych: Password123!"
