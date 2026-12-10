#!/bin/bash
docker compose exec db psql -U dev -d dev_db
