# Modèles recommandés

Le projet installe `phi3` par défaut, car il est léger et adapté aux machines modestes.

| Modèle | RAM minimale | Usage |
| --- | --- | --- |
| `phi3` | 8 Go | Léger, rapide, idéal pour commencer |
| `mistral` | 8 à 16 Go | Bon équilibre qualité/ressources |
| `llama3` | 16 Go | Meilleur raisonnement général |
| `gemma` | 8 Go | Modèle léger et polyvalent |
| `codellama` | 8 Go | Usage orienté code |

## Installer un modèle

```bash
ollama pull mistral
```

Ou avec le script :

```bash
./scripts/add-model.sh mistral
```

## Lister les modèles installés

```bash
ollama list
```

## Supprimer un modèle

```bash
ollama rm mistral
```

## Tester un modèle

```bash
ollama run phi3
```

Ou :

```bash
echo "Qu'est-ce qu'une DMZ ?" | ollama run phi3
```

## Choisir selon les ressources

- 8 Go RAM : `phi3` ou `gemma`
- 16 Go RAM : `mistral` ou `llama3`
- Usage code : `codellama`

Catalogue officiel :

```text
https://ollama.com/library
```
