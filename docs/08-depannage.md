# Dépannage

## Open WebUI affiche "No models available"

Cause probable : Ollama écoute uniquement sur `127.0.0.1`.

Vérifier :

```bash
ss -tulnp | grep 11434
```

Corriger :

```bash
sudo systemctl edit ollama
```

Ajouter :

```ini
[Service]
Environment="OLLAMA_HOST=0.0.0.0"
```

Puis :

```bash
sudo systemctl daemon-reload
sudo systemctl restart ollama
```

## Open WebUI ne démarre pas

Lire les logs :

```bash
docker logs open-webui
```

Vérifier le conteneur :

```bash
docker ps -a
```

Relancer :

```bash
docker start open-webui
```

Si le conteneur est cassé :

```bash
docker rm -f open-webui
sudo ./scripts/install.sh
```

## Le port 3000 est déjà utilisé

Identifier le processus :

```bash
sudo ss -tulnp | grep 3000
```

Solution simple : modifier le port Docker, par exemple `3001:8080`.

## Firewall actif

Vérifier :

```bash
sudo ufw status
```

Autoriser l'interface web :

```bash
sudo ufw allow 3000/tcp
```

Autoriser l'API Ollama uniquement si nécessaire :

```bash
sudo ufw allow 11434/tcp
```

## Mémoire insuffisante

Symptômes possibles :

- lenteurs importantes ;
- processus tué ;
- modèle qui ne répond pas.

Solutions :

- utiliser `phi3` plutôt qu'un modèle plus lourd ;
- arrêter Open WebUI si seul le shell/API est nécessaire ;
- augmenter la RAM de la VM ;
- éviter plusieurs modèles chargés en même temps.

Arrêter Open WebUI :

```bash
docker stop open-webui
```

## Vérification complète

```bash
./scripts/check.sh
```
