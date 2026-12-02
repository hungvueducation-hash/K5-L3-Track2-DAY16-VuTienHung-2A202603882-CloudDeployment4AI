# GitHub Codespaces alternative deployment

This path is an instructor-approval alternative when the class AWS/GCP
sandbox is unavailable. It runs the exact public GHCR image digest inside a
GitHub Codespace, exposes port 8080, and keeps the Gemini key in a repository
Codespaces secret. The runtime uses an OpenRouter free model with tool-calling
support so it does not depend on AWS, Google Cloud, or a paid model account.

Evidence mapping:

- GHCR supplies the immutable image digest.
- Codespaces supplies the remote Linux runtime and public HTTPS endpoint.
- `app/smoke.py` verifies `/ready`, `/version`, and `/chat`.
- `docker logs day16-cloud-chatbot` supplies the matching `chat_ok` line.
- Deleting the Codespace and GHCR package completes cleanup.

The orchestration commands are intentionally run from the local workstation
with GitHub CLI so the Codespace can be deleted even if its container fails.

