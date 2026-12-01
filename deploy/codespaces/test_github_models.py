"""Probe GitHub Models using the ephemeral Codespaces token without printing it."""

from __future__ import annotations

import json
import os
from urllib.error import HTTPError
from urllib.request import Request, urlopen


token = os.environ["GITHUB_TOKEN"]
payload = json.dumps(
    {
        "model": "openai/gpt-4.1-mini",
        "messages": [{"role": "user", "content": "Reply with exactly: cloud ready"}],
        "max_tokens": 20,
    }
).encode()
request = Request(
    "https://models.github.ai/inference/chat/completions",
    data=payload,
    headers={
        "Authorization": f"Bearer {token}",
        "Content-Type": "application/json",
        "Accept": "application/json",
    },
)

try:
    with urlopen(request, timeout=45) as response:
        body = response.read().decode()
except HTTPError as error:
    body = error.read().decode()
    raise SystemExit(f"GITHUB_MODELS_HTTP_{error.code} {body}") from None

try:
    result = json.loads(body)
    print("GITHUB_MODELS_OK " + result["choices"][0]["message"]["content"])
except (json.JSONDecodeError, KeyError, IndexError, TypeError):
    raise SystemExit(f"Unexpected GitHub Models response: {body[:500]}") from None

