# Exemples de configuration

Ce document référence les fichiers nécessaires pour comprendre ou adapter la configuration du projet.

Ils ne sont pas obligatoires pour utiliser le script automatique. Ils servent surtout à documenter ce que le script met en place ou ce que l'on peut lancer manuellement.

## Fichiers

| Fichier | Rôle |
| --- | --- |
| `03-ollama-systemd-override.conf` | Exemple d'override systemd pour exposer Ollama sur le réseau |
| `04-open-webui-docker-compose.yml` | Exemple pour lancer Open WebUI avec Docker Compose |

## Utiliser Docker Compose

Depuis la racine du dépôt :

```bash
docker compose -f docs/04-open-webui-docker-compose.yml up -d
```

Ollama doit déjà être installé sur l'hôte et écouter sur `0.0.0.0:11434`.

## Utiliser l'override systemd

Méthode recommandée :

```bash
sudo systemctl edit ollama
```

Puis reprendre le contenu de :

```text
docs/03-ollama-systemd-override.conf
```
