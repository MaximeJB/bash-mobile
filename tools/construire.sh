#!/bin/bash
# Reconstruit les données de l'app : data/*.json depuis sources/, puis les états de départ et le contrôle des solutions.
# (Le moteur se reconstruit à part : bash tools/moteur/construire.sh)
set -euo pipefail
cd "$(dirname "$0")/.."
python3 tools/construire_donnees.py
mkdir -p /tmp/bm
node tools/calculer.mjs
python3 tools/versionner.py
