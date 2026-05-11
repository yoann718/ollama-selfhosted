#!/usr/bin/env bash
# Télécharger un modèle Ollama supplémentaire.

set -euo pipefail

MODELS_SUGGESTED=("phi3" "mistral" "llama3" "gemma" "codellama")
MODEL="${1:-}"

if [ -z "${MODEL}" ]; then
  echo "Usage : $0 <nom_du_modèle>"
  echo ""
  echo "Modèles suggérés :"
  for model in "${MODELS_SUGGESTED[@]}"; do
    echo "  - ${model}"
  done
  exit 1
fi

if ! command -v ollama >/dev/null 2>&1; then
  echo "[ERROR] Ollama n'est pas installé ou n'est pas dans le PATH." >&2
  exit 1
fi

echo "[INFO] Téléchargement du modèle : ${MODEL}"
ollama pull "${MODEL}"

echo ""
echo "[OK] Modèle '${MODEL}' disponible."
echo "Test rapide : echo 'Bonjour !' | ollama run ${MODEL}"
