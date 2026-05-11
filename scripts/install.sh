#!/usr/bin/env bash
# Installation automatique Ollama + phi3 + Open WebUI.

set -euo pipefail

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

log_info() { echo -e "${BLUE}[INFO]${NC}  $1"; }
log_ok() { echo -e "${GREEN}[OK]${NC}    $1"; }
log_warn() { echo -e "${YELLOW}[WARN]${NC}  $1"; }
log_error() { echo -e "${RED}[ERROR]${NC} $1" >&2; exit 1; }

confirm() {
  local prompt="$1"
  local answer

  if [ "${ASSUME_YES:-}" = "1" ]; then
    log_warn "Confirmation automatique activée pour : ${prompt}"
    return 0
  fi

  read -rp "${prompt} (oui/non) : " answer
  [ "${answer}" = "oui" ]
}

require_root() {
  if [ "${EUID}" -ne 0 ]; then
    log_error "Lancez ce script avec sudo : sudo ./scripts/install.sh"
  fi
}

require_command() {
  command -v "$1" >/dev/null 2>&1 || log_error "Commande requise introuvable : $1"
}

detect_system() {
  [ -f /etc/os-release ] || log_error "Impossible de détecter le système."
  # shellcheck disable=SC1091
  . /etc/os-release
  OS_ID="${ID:-unknown}"
  OS_VERSION="${VERSION_ID:-unknown}"

  command -v apt-get >/dev/null 2>&1 || log_error "Ce script cible Ubuntu/Debian avec apt."
  command -v systemctl >/dev/null 2>&1 || log_error "systemd est requis."

  log_info "Système détecté : ${OS_ID} ${OS_VERSION}"
}

install_base_packages() {
  log_info "Mise à jour de la liste des paquets..."
  apt-get update -qq

  log_info "Installation des dépendances de base..."
  apt-get install -y -qq curl ca-certificates gnupg lsb-release
  log_ok "Dépendances prêtes."
}

install_docker() {
  if command -v docker >/dev/null 2>&1; then
    log_warn "Docker est déjà installé : $(docker --version)"
  else
    log_info "Installation de Docker..."
    apt-get install -y -qq docker.io
    log_ok "Docker installé."
  fi

  systemctl enable docker >/dev/null
  systemctl start docker

  CURRENT_USER="${SUDO_USER:-}"
  if [ -n "${CURRENT_USER}" ] && id "${CURRENT_USER}" >/dev/null 2>&1; then
    usermod -aG docker "${CURRENT_USER}"
    log_ok "Utilisateur ${CURRENT_USER} ajouté au groupe docker."
  else
    log_warn "Utilisateur sudo introuvable, groupe docker non modifié."
  fi
}

install_ollama() {
  if command -v ollama >/dev/null 2>&1; then
    log_warn "Ollama est déjà installé : $(ollama --version)"
  else
    log_info "Installation d'Ollama..."
    curl -fsSL https://ollama.com/install.sh | sh
    log_ok "Ollama installé."
  fi

  systemctl enable ollama >/dev/null
  systemctl start ollama
}

configure_ollama_network() {
  log_info "Configuration d'Ollama sur 0.0.0.0:11434..."

  mkdir -p /etc/systemd/system/ollama.service.d
  cat >/etc/systemd/system/ollama.service.d/override.conf <<'EOF'
[Service]
Environment="OLLAMA_HOST=0.0.0.0"
EOF

  systemctl daemon-reload
  systemctl restart ollama

  sleep 2
  systemctl is-active --quiet ollama || log_error "Le service Ollama n'a pas démarré."
  log_ok "Ollama actif."
}

pull_default_model() {
  local model="${DEFAULT_MODEL:-phi3}"
  log_info "Téléchargement du modèle ${model}..."
  ollama pull "${model}"
  log_ok "Modèle ${model} disponible."
}

get_local_ip() {
  hostname -I | awk '{print $1}'
}

deploy_open_webui() {
  local local_ip="$1"
  [ -n "${local_ip}" ] || log_error "Impossible de détecter l'adresse IP locale."

  log_info "Déploiement d'Open WebUI..."

  if docker ps -a --format '{{.Names}}' | grep -qx "open-webui"; then
    log_warn "Un conteneur open-webui existe déjà."
    confirm "Le supprimer et le recréer" || log_error "Déploiement annulé."
    log_warn "Remplacement du conteneur open-webui..."
    docker rm -f open-webui >/dev/null
  fi

  docker volume create open-webui-data >/dev/null

  docker run -d \
    -p 3000:8080 \
    -e "OLLAMA_BASE_URL=http://${local_ip}:11434" \
    --name open-webui \
    --restart always \
    -v open-webui-data:/app/backend/data \
    ghcr.io/open-webui/open-webui:main >/dev/null

  sleep 3

  if docker ps --format '{{.Names}}' | grep -qx "open-webui"; then
    log_ok "Open WebUI démarré."
  else
    log_error "Open WebUI n'a pas démarré. Consultez : docker logs open-webui"
  fi
}

print_summary() {
  local local_ip="$1"

  echo ""
  echo -e "${GREEN}Installation terminée.${NC}"
  echo ""
  echo -e "Interface Web : ${BLUE}http://${local_ip}:3000${NC}"
  echo -e "API Ollama    : ${BLUE}http://${local_ip}:11434${NC}"
  echo -e "Modèle        : ${YELLOW}${DEFAULT_MODEL:-phi3}${NC}"
  echo ""
  echo -e "${YELLOW}Reconnectez-vous à votre session pour appliquer le groupe docker.${NC}"
  echo -e "${YELLOW}Pensez à filtrer les ports 3000 et 11434 avec un firewall en environnement réel.${NC}"
}

main() {
  require_root
  detect_system
  require_command awk
  require_command hostname

  install_base_packages
  install_docker
  install_ollama
  configure_ollama_network
  pull_default_model

  LOCAL_IP="$(get_local_ip)"
  deploy_open_webui "${LOCAL_IP}"
  print_summary "${LOCAL_IP}"
}

main "$@"
