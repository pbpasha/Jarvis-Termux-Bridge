# FlowOS — n8n Automation Foundation

Status: project scaffold only; no n8n instance deployed and no credentials configured.

## Purpose
FlowOS is the independent automation layer intended to connect mobile, cloud and local-device workflows. n8n is the initial visual workflow engine. JARVIS remains the Android-side assistant/agent; OcuEd may connect later through a separately secured webhook/API adapter.

## Non-negotiable constraints
- ₹0 initial software/subscription budget; use n8n Community Edition and open-source components only.
- Do not assume n8n Cloud is free.
- Do not expose n8n publicly without HTTPS, authentication, encryption key, and restricted access.
- Never put Telegram bot tokens, JARVIS secrets, Supabase service-role keys, or OcuEd student data in workflow exports or Git.
- Do not send student/manuscript data to external AI providers.
- Keep workflows provider-independent; AI nodes are optional and disabled until explicitly configured.

## Initial target architecture
- n8n: visual orchestration and scheduling.
- JARVIS Android agent: local device actions and existing assistant capabilities.
- Secure bridge: authenticated HTTPS/webhook adapter; no direct public access to Termux localhost.
- Future OcuEd adapter: narrow allowlisted operations only; admin authentication and audit trail remain authoritative in OcuEd.

## Current implementation boundary
This repository currently contains the Android JARVIS app/bridge. The n8n project is scaffolded here to preserve continuity; it is not yet connected to JARVIS and has not been deployed. The current repository does not establish a stable documented JARVIS HTTP endpoint, so no guessed endpoint or non-functional workflow has been added.

## Start n8n on a supported Linux Docker host
1. Install Docker Engine and Docker Compose on the host.
2. Copy `.env.example` to `.env` and generate a unique encryption key locally.
3. Run `docker compose up -d`.
4. Restrict the service to localhost or a private network until HTTPS and authentication are configured.
5. Back up the persistent n8n data volume and encryption key together.

Android Termux is the user's current development device, not a dependable always-on cloud host. A local Termux experiment can be evaluated separately, but it must not be presented as persistent cloud automation.

## Delivery sequence
1. Establish a supported n8n runtime without recurring charges.
2. Confirm JARVIS bridge request/response contract from actual code.
3. Import and test Telegram → n8n → JARVIS workflow using test credentials.
4. Add scheduled reminders and task workflows.
5. Add secure OcuEd integration only after the OcuEd task/approval API is ready.
6. Add monitoring, retries, idempotency, backups and access controls.

## Not yet done
- No n8n server deployed.
- No Telegram credentials connected.
- No JARVIS API endpoint assumed or called.
- No OcuEd production integration.
