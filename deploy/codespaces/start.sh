#!/usr/bin/env bash
set -euo pipefail

image='ghcr.io/hungvueducation-hash/day16-cloud-chatbot@sha256:9ddf6cae6ad547a85550cf204fee1ee253f055ed55c18aa8ce926c987e3ceb46'
container='day16-cloud-chatbot'

: "${LLM_API_KEY:?Add LLM_API_KEY as a GitHub Codespaces repository secret.}"

docker pull "$image"
docker rm -f "$container" >/dev/null 2>&1 || true
docker run -d \
  --name "$container" \
  --restart unless-stopped \
  -p 8080:8080 \
  -e APP_VERSION=v1 \
  -e LLM_PROVIDER=openrouter \
  -e LLM_MODEL=nvidia/nemotron-3.5-lightning:free \
  -e LLM_API_KEY \
  "$image"

for _ in $(seq 1 30); do
  if curl -fsS http://127.0.0.1:8080/ready >/dev/null; then
    printf 'CODESPACE_READY image=%s\n' "$image"
    exit 0
  fi
  sleep 2
done

docker logs "$container"
exit 1

