# LLM Coding Rules & Skills

Version-controlled Cursor **rules** and **skills** for AI-assisted development, organized by technology stack and scope.

This repo stores only **custom** rules and skills — not Cursor built-in assets (e.g. `skills-cursor/`).

## Repository structure

```
<technology>/
  global/
    rules/          # Rules that apply across all projects in this stack
    skills/         # Reusable skills for this stack
  projects/
    <project-name>/
      rules/        # Project-specific rules (override or extend global)
      skills/       # Project-specific skills
```

### Current layout

```
.cursor/
  rules/
    public-repo-safety.mdc
  skills/
    sync-remote-rules-skills/    # pull/install symlinks across machines
flutter/
  global/
    rules/
      common.mdc
    skills/
      feature-plan-scaffold/
  projects/
    frontline-frontend/
      rules/        # (empty — add project rules here)
      skills/
        flutter-item-widget-pattern/
        flutter-screen-and-widget-creation/
        frontline-extend-feature-safely/
        frontline-feature-implementation/
```

### Scope guide

| Path | When to use |
|------|-------------|
| `<tech>/global/rules/` | Coding standards, conventions, and guardrails shared by every project in that stack |
| `<tech>/global/skills/` | Reusable workflows (scaffolding, patterns, reviews) not tied to one repo |
| `<tech>/projects/<name>/rules/` | Repo-specific rules: architecture, naming, modules, team conventions |
| `<tech>/projects/<name>/skills/` | Repo-specific workflows: feature modules, deployment, domain logic |

**Precedence:** project rules/skills extend or override global ones for that project. Keep global items generic; put repo-specific detail under `projects/`.

## Adding a new technology

1. Create the top-level folder (e.g. `backend-node/`).
2. Add global scope:

   ```
   backend-node/global/rules/
   backend-node/global/skills/
   ```

3. Add project scope as needed:

   ```
   backend-node/projects/my-api/rules/
   backend-node/projects/my-api/skills/
   ```

4. Document new entries in this README under **Current layout** (or a tech-specific README if the stack grows large).

## Adding rules

**Rules** are Cursor rule files (`.mdc`) that shape agent behavior.

1. Pick scope: `global` (shared) or `projects/<name>` (repo-specific).
2. Create a descriptive file, e.g. `common.mdc`, `api-conventions.mdc`.
3. Keep each file focused on one concern (style, architecture, testing, etc.).
4. Prefer project rules for anything that references a specific codebase layout or module name.

## Adding skills

**Skills** are `SKILL.md` files (optionally with supporting templates/docs in the same folder).

1. Pick scope using the same global vs project rule.
2. Create a folder named after the skill:

   ```
   flutter/global/skills/my-new-skill/SKILL.md
   ```

3. Follow the [Cursor skill format](https://cursor.com/docs): frontmatter with `name` and `description`, then clear step-by-step instructions.
4. Name skills by **what they do**, not by file type (e.g. `flutter-screen-and-widget-creation`, not `screen-skill`).

## Sync across machines

Rules and skills live in GitHub; each machine clones the repo and symlinks into Cursor paths.

**First time (new laptop):**

```bash
git clone https://github.com/YOUR_ORG/llm-rules-skills.git /path/to/llm-rules-skills
REPO="/path/to/llm-rules-skills" TECH=flutter \
  PROJECT="/path/to/frontline-frontend" PROJECT_NAME=frontline-frontend \
  "$REPO/.cursor/skills/sync-remote-rules-skills/scripts/install-links.sh"
```

**Pull updates from GitHub:**

```bash
REPO="/path/to/llm-rules-skills" TECH=flutter \
  PROJECT="/path/to/frontline-frontend" PROJECT_NAME=frontline-frontend \
  "$REPO/.cursor/skills/sync-remote-rules-skills/scripts/pull-and-sync.sh"
```

See [.cursor/skills/sync-remote-rules-skills/SKILL.md](.cursor/skills/sync-remote-rules-skills/SKILL.md) for full workflow (push, verify, troubleshooting).

## Install locally

From the repo root, symlink into Cursor paths.

### Flutter global (user-level)

```bash
REPO="/path/to/llm-coding-roles-skills"

# Global rules → ~/.cursor/rules/
ln -sf "$REPO/flutter/global/rules/common.mdc" ~/.cursor/rules/common.mdc

# Global skills → ~/.cursor/skills/
for skill in "$REPO"/flutter/global/skills/*/; do
  ln -sfn "$skill" ~/.cursor/skills/$(basename "$skill")
done
```

### Flutter project (frontline-frontend)

```bash
REPO="/path/to/llm-coding-roles-skills"
PROJECT="/path/to/frontline-frontend"

mkdir -p "$PROJECT/.cursor/rules" "$PROJECT/.cursor/skills"

# Project rules (when present)
for rule in "$REPO"/flutter/projects/frontline-frontend/rules/*.mdc; do
  [ -f "$rule" ] && ln -sf "$rule" "$PROJECT/.cursor/rules/$(basename "$rule")"
done

# Project skills
for skill in "$REPO"/flutter/projects/frontline-frontend/skills/*/; do
  ln -sfn "$skill" "$PROJECT/.cursor/skills/$(basename "$skill")"
done
```

## Conventions

- **Do not commit** Cursor built-in content (`skills-cursor/`, plugin cache, etc.).
- **Global** = portable across repos in the same stack.
- **Project** = tied to one repository; may reference its folder structure, modules, or tooling.
- Use **kebab-case** for folder and file names.
- One skill per folder; supporting files live beside `SKILL.md`.

## Source notes

- `flutter/global/` content came from `~/.cursor/rules` and `~/.cursor/skills`.
- `flutter/projects/frontline-frontend/skills/` came from `~/.cursor/skills` and `frontline-frontend` branch `tool/cursor-skills`.
