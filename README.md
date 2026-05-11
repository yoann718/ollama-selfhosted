# Ollama Selfhosted

Déployer un serveur IA local avec **Ollama**, le modèle **phi3** et une interface web **Open WebUI**.

Ce dépôt est pensé comme un support clair et réutilisable pour monter une IA locale sur Ubuntu/Debian. La lecture recommandée commence par l'installation manuelle, puis les configurations et usages, et seulement ensuite l'installation automatique par script.

> [!WARNING]
> Ce dépôt est prévu pour un usage local, en lab ou sur réseau privé. Ne l'exposez pas directement sur Internet sans firewall, VPN ou reverse proxy sécurisé.

## Architecture

![Schéma d'architecture](ressources/schema-architecture.svg)

```text
Navigateur
  -> Open WebUI (Docker, port 3000)
  -> Ollama (service systemd, port 11434)
  -> Modèle local phi3
```

## Ce que contient le dépôt

| Dossier/fichier | Rôle |
| --- | --- |
| `docs/` | Guides d'installation, configuration et utilisation |
| `scripts/` | Installation automatique, vérification et maintenance |
| `ressources/` | Schémas et ressources visuelles |
| `LICENSE` | Conditions d'utilisation et de redistribution |

## Prérequis

| Ressource | Minimum | Recommandé |
| --- | --- | --- |
| CPU | 2 coeurs | 4 coeurs |
| RAM | 8 Go | 16 Go |
| Stockage | 40 Go | 60 Go |
| OS | Ubuntu Server 22.04/24.04 ou Debian 12 | Ubuntu Server 24.04 LTS |
| Réseau | NAT ou Bridge | Bridge |

## Ordre de lecture conseillé

1. [Installation manuelle](docs/01-installation-manuelle.md)
2. [Configuration](docs/02-configuration.md)
3. [Override systemd Ollama](docs/03-ollama-systemd-override.conf)
4. [Docker Compose Open WebUI](docs/04-open-webui-docker-compose.yml)
5. [Utilisation shell, API et WebUI](docs/05-utilisation.md)
6. [API REST Ollama](docs/06-api.md)
7. [Modèles recommandés](docs/07-modeles.md)
8. [Dépannage](docs/08-depannage.md)
9. [Installation automatique par script](docs/09-installation-automatique.md)

L'installation manuelle est placée en premier volontairement : elle permet de comprendre chaque étape avant de déléguer l'installation au script.

## Installation automatique

Après avoir lu ou testé la procédure manuelle, l'installation complète peut être lancée avec :

```bash
git clone https://github.com/<votre-utilisateur>/ollama-selfhosted.git
cd ollama-selfhosted
chmod +x scripts/*.sh
sudo ./scripts/install.sh
```

À la fin de l'installation, le script affiche les URL d'accès :

```text
Interface Web : http://IP_DU_SERVEUR:3000
API Ollama    : http://IP_DU_SERVEUR:11434
```

## Scripts disponibles

| Script | Rôle |
| --- | --- |
| `scripts/install.sh` | Installe Ollama, Docker, phi3 et Open WebUI |
| `scripts/check.sh` | Vérifie l'état de l'installation |
| `scripts/add-model.sh` | Télécharge un modèle Ollama supplémentaire |
| `scripts/uninstall.sh` | Supprime Open WebUI et, sur confirmation, Ollama et ses modèles |

## Commandes utiles

```bash
# Vérifier l'installation
./scripts/check.sh

# Ajouter un modèle
./scripts/add-model.sh mistral

# Utiliser phi3 en shell
ollama run phi3

# Arrêter temporairement Open WebUI
docker stop open-webui
```

## Qualité des scripts

Les scripts Bash sont vérifiés avec ShellCheck via GitHub Actions.

Pour lancer le même contrôle en local :

```bash
shellcheck scripts/*.sh
```

## Sécurité

> [!WARNING]
> Ce projet privilégie volontairement la simplicité de déploiement pour un environnement local/lab. Les ports `3000` et `11434` ne doivent pas être exposés publiquement sans protection réseau adaptée.

Pour permettre à Open WebUI de contacter Ollama, le service est configuré sur :

```text
OLLAMA_HOST=0.0.0.0
```

Cela rend l'API Ollama accessible depuis le réseau. Sur un serveur réel, limitez l'accès avec un firewall, un VPN ou des règles réseau adaptées.

## Licence

Ce projet est publié sous licence MIT. Voir [LICENSE](LICENSE).
