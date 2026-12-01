#!/usr/bin/env bash
set -euo pipefail

: "${GITHUB_TOKEN:?Codespaces did not provide GITHUB_TOKEN.}"

response=$(curl -fsS 'https://models.github.ai/inference/chat/completions' \
  -H "Authorization: Bearer $GITHUB_TOKEN" \
  -H 'Content-Type: application/json' \
  -H 'Accept: application/json' \
  --data '{"model":"openai/gpt-4.1-mini","messages":[{"role":"user","content":"Reply with exactly: cloud ready"}],"max_tokens":20}')

printf 'GITHUB_MODELS_RESPONSE %s\n' "$response"

