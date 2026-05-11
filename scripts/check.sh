#!/usr/bin/env bash
# Vérification de l'installation Ollama + Open WebUI.

set -u

GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m'

ok() { echo -e "  ${GREEN}OK${NC}    $1"; }
fail() { echo -e "  ${RED}FAIL${NC}  $1"; }
warn() { echo -e "  ${YELLOW}WARN${NC}  $1"; }

local_ip() {
  hostname -I 2>/dev/null | awk '{print $1}'
}

echo ""
echo "=== Vérification Ollama Selfhosted ==="
echo ""

if command -v ollama >/dev/null 2>&1; then
  ok "Ollama installé : $(ollama --version)"
else
  fail "Ollama non installé"
fi

if command -v systemctl >/dev/null 2>&1 && systemctl is-active --quiet ollama 2>/dev/null; then
  ok "Service Ollama actif"
else
  fail "Service Ollama inactif"
fi

if command -v ss >/dev/null 2>&1 && ss -tlnp 2>/dev/null | grep -q "11434"; then
  PORT_BIND="$(ss -tlnp 2>/dev/null | grep 11434 | awk '{print $4}' | paste -sd ',')"
  if echo "${PORT_BIND}" | grep -Eq '(^|,)(0\.0\.0\.0|\*|\[::\]):11434'; then
    ok "Ollama écoute sur le réseau : ${PORT_BIND}"
  else
    warn "Ollama écoute sur ${PORT_BIND}, possiblement limité au local"
  fi
else
  fail "Port 11434 non détecté"
fi

echo ""
echo "Modèles installés :"
if command -v ollama >/dev/null 2>&1; then
  if ollama list 2>/dev/null | tail -n +2 | grep -q .; then
    ollama list 2>/dev/null | tail -n +2 | sed 's/^/  - /'
  else
    warn "Aucun modèle détecté"
  fi
else
  warn "Impossible de lister les modèles sans Ollama"
fi

echo ""

if command -v docker >/dev/null 2>&1; then
  ok "Docker installé : $(docker --version)"
else
  fail "Docker non installé"
fi

if command -v docker >/dev/null 2>&1 && docker ps --format '{{.Names}}' 2>/dev/null | grep -qx "open-webui"; then
  ok "Open WebUI actif"
else
  fail "Conteneur open-webui non actif"
fi

echo ""
echo "Test API Ollama :"
if command -v curl >/dev/null 2>&1 && curl -fsS --max-time 5 "http://localhost:11434/api/tags" >/dev/null 2>&1; then
  ok "API Ollama joignable en local"
else
  fail "API Ollama non joignable en local"
fi

IP="$(local_ip)"
echo ""
echo "=== Accès ==="
echo ""
echo "  Interface Web : http://${IP:-IP_DU_SERVEUR}:3000"
echo "  API Ollama    : http://${IP:-IP_DU_SERVEUR}:11434"
echo ""
