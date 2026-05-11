# Installation automatique

Le script `scripts/install.sh` installe et configure automatiquement :

- Docker ;
- Ollama ;
- l'exposition réseau d'Ollama sur `0.0.0.0:11434` ;
- le modèle `phi3` ;
- Open WebUI sur le port `3000`.

## Systèmes supportés

Le script cible les distributions basées sur `apt` :

- Ubuntu Server 22.04 LTS ;
- Ubuntu Server 24.04 LTS ;
- Debian 12.

Il nécessite `systemd`.

## Lancer l'installation

```bash
chmod +x scripts/*.sh
sudo ./scripts/install.sh
```

Le script doit être lancé avec `sudo`, car il installe des paquets, configure des services et gère Docker.

## Ce que fait le script

1. Vérifie les droits root.
2. Vérifie que le système utilise `apt`.
3. Met à jour la liste des paquets.
4. Installe Docker si nécessaire.
5. Installe Ollama si nécessaire.
6. Configure `OLLAMA_HOST=0.0.0.0`.
7. Télécharge `phi3`.
8. Lance Open WebUI dans Docker.
9. Affiche les URL d'accès.

## Vérifier après installation

```bash
./scripts/check.sh
```

## Ajouter un modèle

```bash
./scripts/add-model.sh mistral
```

## Désinstaller

```bash
sudo ./scripts/uninstall.sh
```

Le script demande confirmation avant de supprimer Open WebUI, Ollama et les modèles.
