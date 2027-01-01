# Rebase pipeline

Use the pipeline. Never homebrew a rebase.

## Rules

- Drift: `just upstream-check`, exit 0 current, 3 drift, other error
- Rebase: `just rebase <component> <target>` or the upstream-rebase workflow dispatch
- Conflict or red gate: resolve in the tree the pipeline leaves, fold fixes into introducing patches
- Export: `just export-patches <component> <tree> <base>`, revert churn in untouched patches
- Gate: `just verify` green in CI on a PR before merge, never push a rebase straight to main or staging
- Pin bump and patch export are separate commits
- Clean replay, green gate, zero resolutions: auto-merge squash
- Agent-resolved conflicts or folded fixes: PR for John, judgement in PR body
- Stuck: exception with one bounded decision
- No raw `git rebase --onto` on the composed tree, no union-resolve scripts, no manual pin edits outside the pipeline
- Workflow actions pinned by full SHA with version comment, latest, Dependabot daily
- Least permission: top-level `permissions: {}`, explicit scopes per job
- just installs via taiki-e/install-action pinned SHA, fallback none, checksum default

## Conflict resume, any agent

1. Find failed upstream-rebase run, read summary: component, target, failed patch
2. Download conflict artifact, extract, verify .git and git am state present
3. Validate identity: fork base, component, target SHA, patch series, failed patch match summary, reject mismatch
4. Resolve conflicts in preserved tree, fold fixes into introducing patches, git am --continue per patch
5. Export with just export-patches, pin bump separate commit
6. PR for owner, judgement in body, fresh CI just verify green before merge
7. Never homebrew, never marker snapshot, never push rebase straight to main or staging
8. Muse down or other agent: same steps, artifact retained 14 days
9. Each daily attempt uses a dated `rebase-YYYY-MM-DD` branch; a red day retries fresh, the superseded bot-only PR closes and its branch is deleted once the new attempt succeeds, and a rebase PR with human commits is never superseded
