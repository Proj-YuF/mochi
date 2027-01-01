# Agent rules

Rules for anyone, human or agent, working in this repository.

## Commit attribution

- Every commit carries an Assisted-By trailer naming the assisting
  company
- Use the assisting company, for example `Assisted-By: Meta`
- The trailer describes AI usage. It does not replace the author
- No AI tool as co-author, no Gerrit Change-Ids on GitHub

## Commit style

- Small, one logical change per commit
- Short summary line, blank line, then explanatory paragraphs
- Lines stay at or under 72 characters
- Comments say less, specific where it matters, no trailing periods

## Patch folding gate

- Before committing a new patch, check whether it only
  corrects, completes, or restyles what an earlier patch
  introduced. Same files, same feature, no new logical
  change means it belongs in that earlier patch
- If it belongs earlier, do not stack a numbered fixup
  patch. Fold it in instead: edit the earlier patch's
  commit in the composed tree, drop the fixup commit,
  re-export that one patch file, and confirm the whole
  series still applies with `just compose`
- A stacked fix-on-fix patch is a commit-gate failure,
  not a style choice. The only exemption is a fold that
  cannot replay cleanly because later patches overlap
  the same hunks; say so in the commit message, and
  fold at the next rebase instead
- This is a patch set on top of booruview and
  material-web, not a patch set on top of ourselves.
  A fix for an issue a patch introduced edits that
  patch. Never fold rebase or seam fixes into a later
  catch-all patch to avoid conflicts

## Warnings gate

- Do not fix warnings that already exist upstream
- A patch must not introduce new warnings. Any new
  warning is a gate failure and its fix folds into
  the patch that introduced it

## Upstream pins and the rebase pipeline

- Upstream projects are pinned, not vendored. Pins and
  URLs live in the Justfile, the single source of truth
- Use the pipeline. Never homebrew a rebase
- Start with `just upstream-check`, then
  `just rebase <component> <target>` or dispatch the
  upstream-rebase workflow. Never edit patch files by hand
- No raw `git rebase --onto` on the composed tree, no
  union-resolve scripts, no manual pin edits outside
  the pipeline
- Conflict or red gate: resolve in the tree the
  pipeline leaves, fold fixes into introducing patches,
  export with `just export-patches`
- Bump a pin in its own commit and say why. Patch
  export and pin bump are separate commits
- Land via PR, `just verify` green in CI before merge.
  Never push a rebase straight to main or staging
- Clean replay, green gate, zero resolutions:
  auto-merge squash. Agent-resolved conflicts or
  folded fixes: PR for review, judgement in PR body
- Each daily attempt gets a dated branch,
  `rebase-YYYY-MM-DD`. A red day retries fresh the
  next day; once the new attempt succeeds, the
  superseded PR closes and its branch is deleted.
  A rebase PR with human commits is never
  superseded or deleted by the workflow
- Agents use the rebase pipeline skill for any pin
  bump, rebase, patch replay, or patch export

## Workflows

- Actions pinned by full commit SHA with version
  comment, latest version, Dependabot daily
- Least permission always: top-level
  `permissions: {}`, explicit scopes per job
- just installs via taiki-e/install-action pinned
  SHA, fallback none, checksum default
