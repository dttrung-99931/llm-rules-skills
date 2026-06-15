# LLM Rules & Skills

Version-controlled Cursor **rules** and **skills** for AI-assisted work — coding, project management, reporting, planning, and more.

This repo stores only **custom** rules and skills — not Cursor built-in assets (e.g. `skills-cursor/`).

## Repository structure

Top-level folders are **domains**. Each domain uses the same layout:

```
<domain>/
  global/
    rules/          # Rules shared across all work in this domain
    skills/         # Reusable skills for this domain
  projects/
    <project-name>/
      rules/        # Project-specific rules (override or extend global)
      skills/       # Project-specific skills
```

**Examples of domains:**

| Domain | Typical content |
|--------|-----------------|
| `flutter/` | Widget patterns, feature scaffolding, app conventions |
| `project-management/` | Planning, status reports, backlog breakdown, retros |
| `backend-node/` | API conventions, service patterns (when added) |

Not every domain needs `projects/` — domain-wide skills (e.g. planning, reporting) often live entirely under `global/`.

### Current layout

```
.cursor/
  rules/
    public-repo-safety.mdc
  skills/
    sync-remote-rules-skills/    # pull/install symlinks across machines
flutter/                         # domain: mobile / Dart
  global/
    rules/
      common.mdc
    skills/
      feature-plan-scaffold/
  projects/
    frontline-frontend/
      rules/                     # (empty — add project rules here)
      skills/
        flutter-item-widget-pattern/
        flutter-screen-and-widget-creation/
        frontline-extend-feature-safely/
        frontline-feature-implementation/
project-management/              # (planned) planning, reports, etc.
  global/
    rules/
    skills/
```

### Scope guide

| Path | When to use |
|------|-------------|
| `<domain>/global/rules/` | Standards and guardrails shared by every project in that domain |
| `<domain>/global/skills/` | Reusable workflows not tied to one repo (e.g. feature planning, status reports) |
| `<domain>/projects/<name>/rules/` | Repo-specific rules: architecture, naming, modules, team conventions |
| `<domain>/projects/<name>/skills/` | Repo-specific workflows: feature modules, deployment, domain logic |

**Precedence:** project rules/skills extend or override global ones for that project. Keep global items generic; put repo-specific detail under `projects/`.

## Adding a new domain

1. Create the top-level folder (e.g. `project-management/`, `flutter/`, `backend-node/`).
2. Add global scope:

   ```
   project-management/global/rules/
   project-management/global/skills/
   ```

3. Add project scope only when a domain has repo-specific overrides:

   ```
   flutter/projects/my-app/rules/
   flutter/projects/my-app/skills/
   ```

4. Document new entries in this README under **Current layout** (or a domain-specific README if it grows large).

## Adding rules

**Rules** are Cursor rule files (`.mdc`) that shape agent behavior.

1. Pick domain and scope: `global` (shared) or `projects/<name>` (repo-specific).
2. Create a descriptive file, e.g. `common.mdc`, `api-conventions.mdc`.
3. Keep each file focused on one concern (style, architecture, testing, communication, etc.).
4. Prefer project rules for anything that references a specific codebase layout or module name.

## Adding skills

**Skills** are `SKILL.md` files (optionally with supporting templates/docs in the same folder).

1. Pick domain and scope using the same global vs project rule.
2. Create a folder named after the skill:

   ```
   project-management/global/skills/weekly-status-report/SKILL.md
   flutter/global/skills/feature-plan-scaffold/SKILL.md
   ```

3. Follow the [Cursor skill format](https://cursor.com/docs): frontmatter with `name` and `description`, then clear step-by-step instructions.
4. Name skills by **what they do**, not by file type (e.g. `weekly-status-report`, `flutter-screen-and-widget-creation`).

## Sync across machines

Rules and skills live in GitHub; each machine clones the repo and symlinks into Cursor paths.

`DOMAIN` in the sync scripts is the **top-level domain folder name** (e.g. `flutter`, `project-management`).

**First time (new laptop):**

```bash
git clone https://github.com/YOUR_ORG/llm-rules-skills.git /path/to/llm-rules-skills
REPO="/path/to/llm-rules-skills" DOMAIN=flutter \
  PROJECT="/path/to/frontline-frontend" PROJECT_NAME=frontline-frontend \
  "$REPO/.cursor/skills/sync-remote-rules-skills/scripts/install-links.sh"
```

**Pull updates from GitHub:**

```bash
REPO="/path/to/llm-rules-skills" DOMAIN=flutter \
  PROJECT="/path/to/frontline-frontend" PROJECT_NAME=frontline-frontend \
  "$REPO/.cursor/skills/sync-remote-rules-skills/scripts/pull-and-sync.sh"
```

For domain-only work (no app repo), omit `PROJECT` and `PROJECT_NAME`:

```bash
REPO="/path/to/llm-rules-skills" DOMAIN=project-management \
  "$REPO/.cursor/skills/sync-remote-rules-skills/scripts/pull-and-sync.sh"
```

See [.cursor/skills/sync-remote-rules-skills/SKILL.md](.cursor/skills/sync-remote-rules-skills/SKILL.md) for full workflow (push, verify, troubleshooting).

## Install locally

From the repo root, symlink into Cursor paths. Replace `<domain>` with the folder you want (e.g. `flutter`, `project-management`).

### Domain global (user-level)

```bash
REPO="/path/to/llm-rules-skills"
DOMAIN="flutter"   # or project-management, etc.

# Global rules → ~/.cursor/rules/
for rule in "$REPO/$DOMAIN/global/rules/"*.mdc; do
  [ -f "$rule" ] && ln -sf "$rule" ~/.cursor/rules/$(basename "$rule")
done

# Global skills → ~/.cursor/skills/
for skill in "$REPO/$DOMAIN/global/skills/"*/; do
  [ -d "$skill" ] && ln -sfn "$skill" ~/.cursor/skills/$(basename "$skill")
done

# Repo meta skills → ~/.cursor/skills/
for skill in "$REPO/.cursor/skills/"*/; do
  [ -d "$skill" ] && ln -sfn "$skill" ~/.cursor/skills/$(basename "$skill")
done
```

### Domain project (optional)

```bash
REPO="/path/to/llm-rules-skills"
DOMAIN="flutter"
PROJECT="/path/to/frontline-frontend"
PROJECT_NAME="frontline-frontend"

mkdir -p "$PROJECT/.cursor/rules" "$PROJECT/.cursor/skills"

for rule in "$REPO/$DOMAIN/projects/$PROJECT_NAME/rules/"*.mdc; do
  [ -f "$rule" ] && ln -sf "$rule" "$PROJECT/.cursor/rules/$(basename "$rule")"
done

for skill in "$REPO/$DOMAIN/projects/$PROJECT_NAME/skills/"*/; do
  [ -d "$skill" ] && ln -sfn "$skill" "$PROJECT/.cursor/skills/$(basename "$skill")
done
```

## Conventions

- **Do not commit** Cursor built-in content (`skills-cursor/`, plugin cache, etc.).
- **Do not commit** credentials or personal machine paths — see [.cursor/rules/public-repo-safety.mdc](.cursor/rules/public-repo-safety.mdc).
- **Global** = portable across repos or work within the same domain.
- **Project** = tied to one repository; may reference its folder structure, modules, or tooling.
- Use **kebab-case** for folder and file names.
- One skill per folder; supporting files live beside `SKILL.md`.

## Source notes

- `flutter/global/` content came from `~/.cursor/rules` and `~/.cursor/skills`.
- `flutter/projects/frontline-frontend/skills/` came from `~/.cursor/skills` and `frontline-frontend` branch `tool/cursor-skills`.
