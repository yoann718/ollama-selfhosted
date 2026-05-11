# Installation manuelle

Ce guide reprend l'installation complète d'un serveur IA local avec Ubuntu/Debian, Ollama, `phi3` et Open WebUI.

## 1. Préparer le serveur

Système recommandé :

- Ubuntu Server 22.04 LTS ou 24.04 LTS
- Debian 12 possible, avec `systemd`
- OpenSSH Server activé si le serveur est administré à distance

Ressources recommandées :

| Ressource | Minimum | Recommandé |
| --- | --- | --- |
| vCPU | 2 | 4 |
| RAM | 8 Go | 16 Go |
| Disque | 40 Go | 60 Go |
| Réseau | NAT ou Bridge | Bridge |

Pendant l'installation du serveur :

- créer un utilisateur administrateur ;
- utiliser un partitionnement simple ;
- éviter les paquets optionnels inutiles ;
- activer SSH si nécessaire.

## 2. Mettre à jour le système

```bash
sudo apt update
sudo apt upgrade -y
```

## 3. Installer Ollama

```bash
curl -fsSL https://ollama.com/install.sh | sh
```

Vérifier :

```bash
ollama --version
sudo systemctl status ollama
```

Le service doit être `active (running)`.

## 4. Exposer Ollama sur le réseau

Par défaut, Ollama écoute souvent sur `127.0.0.1:11434`. Pour que le conteneur Open WebUI puisse le joindre, configurez le service sur `0.0.0.0`.

```bash
sudo systemctl edit ollama
```

Ajouter :

```ini
[Service]
Environment="OLLAMA_HOST=0.0.0.0"
```

Recharger et redémarrer :

```bash
sudo systemctl daemon-reload
sudo systemctl restart ollama
```

Vérifier :

```bash
ss -tulnp | grep 11434
```

Le port doit être visible sur `*:11434` ou `0.0.0.0:11434`.

## 5. Installer le modèle phi3

```bash
ollama pull phi3
ollama list
```

Test en console :

```bash
ollama run phi3
```

Quitter le mode interactif :

```text
/bye
```

## 6. Installer Docker

```bash
sudo apt install docker.io -y
sudo systemctl enable docker
sudo systemctl start docker
```

Ajouter l'utilisateur courant au groupe Docker :

```bash
sudo usermod -aG docker "$USER"
```

Reconnectez-vous à la session pour appliquer le changement de groupe.

Vérifier :

```bash
docker --version
```

## 7. Déployer Open WebUI

Récupérer l'adresse IP du serveur :

```bash
hostname -I
```

Lancer Open WebUI :

```bash
docker run -d \
  -p 3000:8080 \
  -e OLLAMA_BASE_URL=http://IP_DU_SERVEUR:11434 \
  --name open-webui \
  --restart always \
  -v open-webui-data:/app/backend/data \
  ghcr.io/open-webui/open-webui:main
```

Remplacer `IP_DU_SERVEUR` par l'adresse réelle, par exemple `192.168.1.22`.

Vérifier :

```bash
docker ps
```

## 8. Accéder à l'interface

Dans un navigateur :

```text
http://IP_DU_SERVEUR:3000
```

Créer le compte administrateur au premier lancement.

Dans Open WebUI :

1. Aller dans **Admin > Connexions**.
2. Configurer l'API Ollama : `http://IP_DU_SERVEUR:11434`.
3. Enregistrer puis actualiser.
4. Vérifier que `phi3:latest` apparaît dans la liste des modèles.

## 9. Valider l'installation

Depuis le serveur :

```bash
curl http://localhost:11434/api/tags
docker ps
ollama list
```

Depuis un poste du réseau :

```text
http://IP_DU_SERVEUR:3000
```
