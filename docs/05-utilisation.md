# Utilisation

Ollama peut être utilisé de trois manières : en shell, via API REST ou avec Open WebUI.

## Mode shell

Le mode shell est le plus léger. Il ne nécessite pas Open WebUI.

```bash
ollama run phi3
```

Exemple :

```text
Explique-moi ce qu'est une DMZ en 5 lignes.
```

Quitter :

```text
/bye
```

Utilisation en une ligne :

```bash
echo "Explique-moi le protocole HTTPS" | ollama run phi3
```

## API REST

Ollama expose une API sur le port `11434`.

```bash
curl http://localhost:11434/api/generate -d '{
  "model": "phi3",
  "prompt": "Explique-moi le NAT en 3 lignes",
  "stream": false
}'
```

Voir [06-api.md](06-api.md) pour plus d'exemples.

## Open WebUI

Open WebUI fournit une interface graphique accessible depuis un navigateur :

```text
http://IP_DU_SERVEUR:3000
```

Elle est utile pour :

- les démonstrations ;
- les équipes non techniques ;
- les tests rapides ;
- la gestion de conversations.

## Comparaison

| Mode | Ressources | Performance | Confort |
| --- | --- | --- | --- |
| Shell | Faible | Maximale | Technique |
| API REST | Faible | Maximale | Scriptable |
| Open WebUI | Moyenne | Légèrement inférieure | Très confortable |

## Arrêter temporairement Open WebUI

```bash
docker stop open-webui
```

Cela libère les ressources utilisées par le conteneur et coupe l'accès au port `3000`.

Redémarrer :

```bash
docker start open-webui
```
