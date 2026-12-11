#!/usr/bin/env bash
# Tests: ./bin-test.sh [phpunit-Argumente]
# 1. Französisch nach den Regeln des französischen Teams: fr-po-pruefen aus dem Nachbar-Repo tools auf dem Host,
#    Ausnahmen in fr-ausnahmen.toml. 2. PHPUnit im Container, PHP ist lokal nicht installiert. Das Repo ist dort nur
#    lesend eingebunden: Der Code-Lauf auf dem Server darf Tests ändern und dieses Skript starten, ein Test darf es
#    darum nicht umschreiben. Beschreibbar nur für composer install ohne Skripte und Plugins.
set -euo pipefail
cd "$(dirname "$0")"
fr_po_pruefen=../tools/fr_po_pruefen.py
[ -x "$fr_po_pruefen" ] || { echo "fehlt: $fr_po_pruefen (git clone https://github.com/gstrainovic/tools ../tools)" >&2; exit 1; }
fr=0
"$fr_po_pruefen" translations/*-fr_FR.po --ausnahmen fr-ausnahmen.toml || fr=$?
docker run --rm -u "$(id -u):$(id -g)" -v "$PWD":/app -w /app -e COMPOSER_HOME=/tmp/composer composer:2 \
  sh -c 'test -d vendor || composer install -q --no-interaction --no-scripts --no-plugins'
docker run --rm -u "$(id -u):$(id -g)" -v "$PWD":/app:ro -w /app composer:2 \
  sh -c 'vendor/bin/phpunit --do-not-cache-result "$@"' -- "$@"
exit "$fr"
