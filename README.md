# Personal ops runner

Protected, generic GitHub Actions delivery runner for personal targets.

This repository is **public by design** so GitHub Free can use environments, required reviewers, and protected branches. It contains **no secret values**. Deploy credentials live only in the `production` environment; target repositories remain private.

## Why this repo exists

The personal system is split into four layers:

- `dev-setup` — host/platform: OS bootstrap, toolchain pins, `gh`/`bws`/agents, auth, `~/src` layout.
- `yolo-dev` — portable agent product: protocol, skill, runner contract, L2 worker, publication.
- target repos (`yolo-trader`, future targets) — application code, tests, deploy metadata.
- **`ops` (this repo)** — protected delivery boundary: one generic workflow, fixed task scripts, environment secrets, and no arbitrary shell.

`yolo-dev` must remain adoptable by others and must not depend on `dev-setup`. This repo is personal delivery automation, not a YOLO product component.

## Planned task model

One `.github/workflows/ops.yml` dispatches a fixed allowlist:

- `dry-run`
- `run-tests`
- `deploy-backend`
- `deploy-worker`

Inputs: `task`, `target`, `ref` (full 40-character SHA), `args_json`. New use cases add a task/job/script, not a new workflow.

## Security boundaries

- No secrets, account IDs, or private keys in this repository, issues, or logs.
- Deploy secrets only in the `production` GitHub Environment.
- `TARGET_READ_TOKEN` is `Contents: read` on the private target repository.
- The agent's ops trigger token is `Actions: write` only; it cannot write contents, set secrets, or approve the environment.
- The agent's code token is scoped to target repos, not this repo's settings.
- `main` is protected; workflow and script paths require CODEOWNERS review.
- Fork PRs never receive secrets. Do not use `pull_request_target` with untrusted code.
- Actions are pinned by full SHA.

## Tracking

- Parent: #1 — Protected generic ops runner: design, sequencing, qualification
- S1: #2 — repo governance, protection, environment
- S2: #3 — generic workflow/task allowlist
- S3: #4 — target registry/fixed scripts
- S4: #5 — environment secrets and target read token
- S5: #6 — token separation and negative tests
- S6: #7 — CI gating and immutable deploy
- S7: #8 — end-to-end yolo-trader deploy
- S8: #9 — contract docs and host token removal

## Trigger

```bash
gh workflow run ops.yml -R normzhou/ops \
  -f task=deploy-worker \
  -f target=yolo-trader \
  -f ref=<40-character-sha> \
  -f args_json='{}'
```

Implementation is tracked in the sub-issues; this README will be expanded by S8.
