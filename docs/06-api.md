# API REST Ollama

Ollama expose une API HTTP sur le port `11434`.

Adresse locale :

```text
http://localhost:11434
```

Adresse réseau :

```text
http://IP_DU_SERVEUR:11434
```

## Générer une réponse

```bash
curl http://localhost:11434/api/generate -d '{
  "model": "phi3",
  "prompt": "Explique-moi le NAT en 3 lignes",
  "stream": false
}'
```

## Lister les modèles

```bash
curl http://localhost:11434/api/tags
```

## Vérifier que le service répond

```bash
curl http://localhost:11434/
```

## Exemple Bash

```bash
#!/bin/bash
set -euo pipefail

OLLAMA_URL="http://localhost:11434"
MODEL="phi3"
PROMPT="${1:-}"

if [ -z "$PROMPT" ]; then
  echo "Usage: $0 \"Votre question\""
  exit 1
fi

curl -s "$OLLAMA_URL/api/generate" \
  -H "Content-Type: application/json" \
  -d "{\"model\":\"$MODEL\",\"prompt\":\"$PROMPT\",\"stream\":false}" \
  | python3 -c "import sys,json; print(json.load(sys.stdin)['response'])"
```

## Exemple Python

```python
import requests

OLLAMA_URL = "http://localhost:11434"
MODEL = "phi3"


def ask(prompt: str) -> str:
    response = requests.post(
        f"{OLLAMA_URL}/api/generate",
        json={"model": MODEL, "prompt": prompt, "stream": False},
        timeout=120,
    )
    response.raise_for_status()
    return response.json()["response"]


if __name__ == "__main__":
    print(ask("Explique-moi ce qu'est un pare-feu en 5 lignes."))
```

## Sécurité

Si `OLLAMA_HOST=0.0.0.0`, l'API est accessible depuis le réseau. Limitez l'accès au port `11434` avec un firewall ou un réseau privé.
