# Security

## Public repository rule

This repository is intentionally public so GitHub Free can use environments, required reviewers, and protected branches. **Never commit secret values here.** Public visibility applies to workflow code, scripts, target names, and documentation — not credentials.

## Secret handling

- Deploy credentials live only in the `production` GitHub Environment.
- Target repository access uses a fine-grained `TARGET_READ_TOKEN` with `Contents: read`.
- Secret values must never appear in source, issues, pull requests, logs, artifacts, or shell history.
- Use `::add-mask::` for derived values that are not automatically masked.
- Do not use `pull_request_target` with untrusted code; fork pull requests do not receive secrets.

## Token separation

- **Code token:** target repositories only; content/pull-request permissions needed for development.
- **Ops trigger token:** this repository only; `Actions: write` and `Contents: read`; no settings, secrets, environments, or contents write.
- **Owner/admin token:** not available to the agent.
- The agent may trigger allowed tasks but must not be able to edit workflows/scripts, set secrets, approve deployments, or merge protected PRs.

## Branch and environment protection

- `main` is protected: pull requests, CODEOWNERS review, no force pushes/deletions, no admin bypass.
- The `production` environment requires reviewer `normzhou` initially.
- Workflow and script paths are CODEOWNERS-protected.
- Only full commit SHAs may be deployed.

## Incident and rotation

- Revoke the ops trigger token or code token if exposed.
- Rotate the affected deploy secret in the `production` environment.
- Preserve run logs and affected commit/run identities for diagnosis.
- Do not weaken protections to recover from a failure.

## Reporting

This is a personal repository. Report security issues privately to the repository owner rather than opening a public issue with secret material.
