#!/bin/sh
# All-cards split engine container entry point. The server starts the engine directly: the Qwen image's setup would put its own engine back.
# The config lives on the /data volume; it is not named strata-*.json, so the Qwen image's setup never takes it.
set -e
cd /opt/strata
D="${STRATA_DATA:-/data}"
# STRATA_SPLIT_CARDS is the card count baked into the image (Dockerfile.split); 4 keeps the measured split.json defaults.
CARDS="${STRATA_SPLIT_CARDS:-4}"
if [ "$CARDS" = "4" ]; then DEF_CFG="$D/config/split.json"; else DEF_CFG="$D/config/split-$CARDS.json"; fi
CFG="${SPLIT_CONFIG:-$DEF_CFG}"
# Card count and lanes are separate: SPLIT_LANES overrides the per-card default (4 lanes on 4 cards, 1 on 2).
[ -f "$CFG" ] || .venv/bin/python split-config.py "$D/config" "$CFG" "${SPLIT_LANES:-}" "$CARDS"
exec .venv/bin/python terminal/serve/server.py --engine strata --config "$CFG" --host 0.0.0.0 --port "${PORT:-8080}"
