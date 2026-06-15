---
name: sync-remote-rules-skills
description: >-
  Syncs Cursor rules and skills from the llm-rules-skills GitHub repo to a local
  machine: first-time clone + symlink install, git pull updates, and refresh
  symlinks into ~/.cursor and project .cursor folders. Use when setting up a new
  laptop, pulling remote rule/skill updates, or syncing after pushing changes
  to GitHub.
disable-model-invocation: true
---

# Sync remote rules & skills

Keep **rules** and **skills** in sync across machines via this GitHub repo. Source of truth is the remote; local Cursor paths are **symlinks** into the cloned repo.

## Paths (set once per machine)

```bash
export REPO="/path/to/llm-rules-skills"          # clone location
export DOMAIN="flutter"                            # domain folder under REPO
export PROJECT_NAME="frontline-frontend"         # optional: project key under DOMAIN/projects/
export PROJECT="/path/to/frontline-frontend"     # optional: local app repo
```

Never commit real paths — set these in your shell profile or pass inline when running scripts.

## Workflows

### A. First time on a new laptop

```
Task Progress:
- [ ] 1. Clone the repo
- [ ] 2. Run install-links.sh
- [ ] 3. Verify symlinks
```

```bash
git clone https://github.com/YOUR_ORG/llm-rules-skills.git "$REPO"
REPO="$REPO" DOMAIN="$DOMAIN" PROJECT="$PROJECT" PROJECT_NAME="$PROJECT_NAME" \
  "$REPO/.cursor/skills/sync-remote-rules-skills/scripts/install-links.sh"
```

### B. Pull updates from GitHub (other laptop)

```
Task Progress:
- [ ] 1. Run pull-and-sync.sh
- [ ] 2. Confirm git status is clean
- [ ] 3. Spot-check a changed rule/skill via symlink target
```

```bash
REPO="$REPO" DOMAIN="$DOMAIN" PROJECT="$PROJECT" PROJECT_NAME="$PROJECT_NAME" \
  "$REPO/.cursor/skills/sync-remote-rules-skills/scripts/pull-and-sync.sh"
```

This runs `git pull` in `$REPO`, then refreshes all symlinks. No restart needed — Cursor reads linked files on disk.

### C. Push changes from current laptop

```
Task Progress:
- [ ] 1. Review diff for secrets and personal paths (see public-repo-safety rule)
- [ ] 2. Commit and push
- [ ] 3. On other laptop: run pull-and-sync.sh
```

```bash
cd "$REPO"
git status
git diff
# user commits when ready — only commit when explicitly asked
git push origin main
```

## What gets linked

| Source in repo | Target |
|----------------|--------|
| `<domain>/global/rules/*.mdc` | `~/.cursor/rules/` |
| `<domain>/global/skills/*/` | `~/.cursor/skills/` |
| `.cursor/skills/*/` (repo meta skills) | `~/.cursor/skills/` |
| `<domain>/projects/<name>/rules/*.mdc` | `$PROJECT/.cursor/rules/` (if `PROJECT` set) |
| `<domain>/projects/<name>/skills/*/` | `$PROJECT/.cursor/skills/` (if `PROJECT` set) |

Repo-local rules under `.cursor/rules/` (e.g. `public-repo-safety.mdc`) apply when editing this repo only — they are **not** symlinked to `~/.cursor/rules/`.

## Scripts

Run from anywhere; both accept env vars or flags.

**install-links.sh** — create/refresh symlinks without pulling:

```bash
REPO="/path/to/llm-rules-skills" \
  "$REPO/.cursor/skills/sync-remote-rules-skills/scripts/install-links.sh"

# with project scope
REPO="/path/to/llm-rules-skills" DOMAIN=flutter \
  PROJECT="/path/to/frontline-frontend" PROJECT_NAME=frontline-frontend \
  "$REPO/.cursor/skills/sync-remote-rules-skills/scripts/install-links.sh"
```

**pull-and-sync.sh** — `git pull` then `install-links.sh`:

```bash
REPO="/path/to/llm-rules-skills" \
  "$REPO/.cursor/skills/sync-remote-rules-skills/scripts/pull-and-sync.sh"
```

## Verify

```bash
# global rule points into REPO
readlink ~/.cursor/rules/common.mdc

# global skill points into REPO
readlink ~/.cursor/skills/feature-plan-scaffold

# project skill (when PROJECT set)
readlink "$PROJECT/.cursor/skills/frontline-feature-implementation"
```

Expected: each `readlink` resolves under `$REPO/...`.

## Troubleshooting

| Issue | Fix |
|-------|-----|
| `git pull` conflicts | Resolve in `$REPO`, commit, then re-run `install-links.sh` |
| Broken symlink after rename/delete | Re-run `install-links.sh` |
| New skill not visible | Confirm folder exists under repo, re-run `install-links.sh` |
| Wrong file loaded | `readlink` the symlink; ensure `REPO` points to the intended clone |
| Multiple domains | Run `install-links.sh` per `DOMAIN`; global targets share `~/.cursor/` — last link wins for same basename |

## Agent checklist

When the user asks to sync or set up rules/skills on a machine:

1. Confirm `$REPO` clone exists; clone if missing.
2. Ask for `DOMAIN` and optional `PROJECT` / `PROJECT_NAME` if not provided.
3. Run `pull-and-sync.sh` (updates) or `install-links.sh` (links only).
4. Verify symlinks with `readlink`.
5. Remind: sanitize content before push (no credentials, no personal paths).
