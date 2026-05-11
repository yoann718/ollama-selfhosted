#!/usr/bin/env bash
# Désinstallation Ollama + Open WebUI.

set -euo pipefail

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

if [ "${EUID}" -ne 0 ]; then
  echo -e "${RED}[ERROR]${NC} Lancez ce script avec sudo : sudo ./scripts/uninstall.sh" >&2
  exit 1
fi

echo -e "${YELLOW}[!] Ce script peut supprimer Open WebUI, Ollama et les modèles locaux.${NC}"
echo ""
read -rp "Supprimer le conteneur Open WebUI ? (oui/non) : " remove_webui
read -rp "Supprimer Ollama et ses fichiers système ? (oui/non) : " remove_ollama
read -rp "Supprimer les modèles Ollama locaux ? (oui/non) : " remove_models

if [ "${remove_models}" = "oui" ]; then
  echo -e "${YELLOW}[!] Les modèles locaux peuvent être volumineux à retélécharger.${NC}"
  read -rp "Confirmer la suppression des modèles en tapant SUPPRIMER : " confirm_models
  if [ "${confirm_models}" != "SUPPRIMER" ]; then
    echo -e "${YELLOW}[WARN]${NC} Suppression des modèles annulée."
    remove_models="non"
  fi
fi

if [ "${remove_webui}" = "oui" ]; then
  if command -v docker >/dev/null 2>&1 && docker ps -a --format '{{.Names}}' | grep -qx "open-webui"; then
    echo -e "${GREEN}[OK]${NC} Suppression du conteneur open-webui..."
    docker rm -f open-webui >/dev/null
  else
    echo -e "${YELLOW}[WARN]${NC} Aucun conteneur open-webui détecté."
  fi

  if command -v docker >/dev/null 2>&1 && docker volume ls --format '{{.Name}}' | grep -qx "open-webui-data"; then
    read -rp "Supprimer aussi le volume Docker open-webui-data ? (oui/non) : " remove_volume
    if [ "${remove_volume}" = "oui" ]; then
      docker volume rm open-webui-data >/dev/null
      echo -e "${GREEN}[OK]${NC} Volume open-webui-data supprimé."
    fi
  fi
fi

if [ "${remove_ollama}" = "oui" ]; then
  echo -e "${GREEN}[OK]${NC} Arrêt du service Ollama..."
  systemctl stop ollama 2>/dev/null || true
  systemctl disable ollama 2>/dev/null || true

  rm -rf /etc/systemd/system/ollama.service.d
  rm -f /etc/systemd/system/ollama.service
  rm -f /usr/local/bin/ollama
  systemctl daemon-reload
fi

if [ "${remove_models}" = "oui" ]; then
  for dir in /usr/share/ollama /var/lib/ollama; do
    if [ -d "${dir}" ]; then
      echo -e "${GREEN}[OK]${NC} Suppression de ${dir}..."
      rm -rf "${dir}"
    fi
  done
fi

echo ""
echo -e "${GREEN}Désinstallation terminée.${NC}"
