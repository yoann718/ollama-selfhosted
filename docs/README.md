# Documentation

Cette documentation suit l'ordre recommandé pour comprendre le projet avant de l'automatiser.

> [!WARNING]
> Ce dépôt est conçu pour un usage local, en lab ou sur réseau privé. Ne publiez pas les ports `3000` et `11434` sur Internet sans firewall, VPN ou reverse proxy sécurisé.

## 1. Installation manuelle

Commencer ici :

- [Installation manuelle](01-installation-manuelle.md)

Ce guide explique chaque étape : serveur Ubuntu/Debian, installation d'Ollama, exposition réseau, modèle `phi3`, Docker et Open WebUI.

## 2. Configuration et utilisation

Une fois l'installation comprise ou réalisée :

- [Configuration](02-configuration.md)
- [Override systemd Ollama](03-ollama-systemd-override.conf)
- [Docker Compose Open WebUI](04-open-webui-docker-compose.yml)
- [Utilisation shell, API et WebUI](05-utilisation.md)
- [API REST Ollama](06-api.md)
- [Modèles recommandés](07-modeles.md)
- [Dépannage](08-depannage.md)

## 3. Installation automatique

Quand le fonctionnement est clair, le script permet de rejouer l'installation plus rapidement :

- [Installation automatique par script](09-installation-automatique.md)

Le script reprend les étapes de l'installation manuelle et les applique automatiquement sur Ubuntu/Debian.
