# Personal ops runner

Protected, generic GitHub Actions delivery runner for personal targets.

This repository is **public by design** so GitHub Free can use environments, required reviewers, and protected branches. It contains **no secret values**. Deploy credentials live only in the `production` environment; private target repositories are never named here.

## Why this repo exists

The personal system is split into four layers:

- host setup — OS bootstrap, toolchain pins, CLI tools, agents, auth, and workspace layout.
- agent product — the portable agent protocol, skill, runner contract, and automated worker.
- target apps — application code, tests, and deploy metadata, kept in private repositories.
- **this repo** — protected delivery boundary: one generic workflow, fixed task scripts, environment secrets, and no arbitrary shell.

The agent product must remain portable to other adopters and must not depend on the host setup. This repo is personal delivery automation, not part of the agent product.

## Planned task model

One `.github/workflows/ops.yml` dispatches a fixed allowlist:

- `dry-run`
- `run-tests`
- `deploy-backend`
- `deploy-worker`

Inputs: `task`, `target`, `ref` (full 40-character SHA), `args_json`. New use cases add a task/job/script, not a new workflow. The private target repository is supplied through the `TARGET_REPOSITORY` environment secret, never this repository's config.

## Security boundaries

- No secrets, account IDs, or private keys in this repository, issues, or logs.
- Deploy secrets only in the `production` GitHub Environment.
- `TARGET_READ_TOKEN` is `Contents: read` on the private target repository.
- `TARGET_REPOSITORY` names the private target only inside the environment secret.
- The agent's ops trigger token is `Actions: write` only; it cannot write contents, set secrets, or approve the environment.
- The agent's code token is scoped to target repositories, not this repo's settings.
- `main` is protected; workflow and script paths require CODEOWNERS review.
- Fork PRs never receive secrets. Do not use `pull_request_target` with untrusted code.
- Actions are pinned by full SHA where possible.

## Tracking

- Parent: #1 — Protected generic ops runner: design, sequencing, qualification
- S1: #2 — repo governance, protection, environment
- S2: #3 — generic workflow/task allowlist
- S3: #4 — target registry/fixed scripts
- S4: #5 — environment secrets and target read token
- S5: #6 — token separation and negative tests
- S6: #7 — CI gating and immutable deploy
- S7: #8 — end-to-end primary target deploy
- S8: #9 — contract docs and host token removal

## Trigger

```bash
gh workflow run ops.yml -R normzhou/ops \
  -f task=deploy-worker \
  -f target=primary \
  -f ref=<40-character-sha> \
  -f args_json='{}'
```

Implementation is tracked in the sub-issues; this README will be expanded by S8.
