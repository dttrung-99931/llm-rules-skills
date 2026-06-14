---
name: feature-plan-scaffold
description: Scaffolds feature implementation plans from brief user requirements by exploring the codebase, asking scope questions, and producing a separate requirement file plus a detailed implementation plan with todos. Use when the user provides a basic feature requirement, asks to create/plan/scaffold a feature plan, or references .cursor/plans requirement files.
disable-model-invocation: true
---

# Feature plan scaffold

Turn a **brief requirement** into two files the user can iterate on separately:

| File | Owner | Purpose |
|------|-------|---------|
| `.cursor/plans/requirements/{feature-slug}.md` | User | Raw intent, bullets, SQL, notes — refine over time |
| `.cursor/plans/{feature-slug}.plan.md` | Agent | Derived understanding, scope, tasks, flow, test plan |

**Do not edit the requirement file** unless the user asks. **Do not edit the plan file** when the user only wants to refine requirements.

## Workflow

```
Task Progress:
- [ ] 1. Read requirement (or create requirement file from user message)
- [ ] 2. Explore codebase for existing patterns, hooks, gaps
- [ ] 3. Ask 1–2 critical scope questions if ambiguous
- [ ] 4. Write brief understanding + split scope (in / out)
- [ ] 5. Produce implementation plan with todos
- [ ] 6. Present plan; user refines requirement or approves
```

### Step 1 — Requirement file

If the user pasted requirements in chat, save them to:

`.cursor/plans/requirements/{feature-slug}.md`

Use [requirement-template.md](templates/requirement-template.md). Keep the user's wording; only add structure (title, sections) if missing.

**Slug:** lowercase kebab-case from feature name, e.g. `user-device-after-login`, `integrate-fcm-notification`.

### Step 2 — Codebase exploration

Before planning, search for:

- Existing services, controllers, bindings, routes touched by the feature
- Supabase tables/fields in `lib/core/constants/supabase/`
- Similar features to mirror (service + dto + impl + binding + controller)
- Entry points (login flow, `GlobalController.init`, app startup)
- Dependencies already in `pubspec.yaml` vs new libs needed
- Gaps between requirement and current code

Summarize findings briefly in the plan — cite specific file paths.

### Step 3 — Clarifying questions

Ask **only when** the answer changes the plan significantly. Use AskQuestion with 2–4 options.

Examples from real planning:

- FCM now vs `fcm_token = null` later
- DB migration in-repo vs remote-only vs user handles separately
- Rename/refactor scope vs minimal additive change

If the requirement is clear enough, skip questions and state assumptions under **Scope (confirmed)** or **Assumptions**.

### Step 4 — Brief understanding

In the plan, open with 2–4 sentences:

- What the feature does
- Where it hooks into the app
- Key technical decisions (storage, service layer, trigger point)

Add a mermaid sequence or flowchart when multiple components interact.

### Step 5 — Implementation plan

Use [implementation-plan-template.md](templates/implementation-plan-template.md).

**Task breakdown rules:**

1. One todo per cohesive deliverable (constants, new service, controller wiring, caller updates)
2. Order by dependency (constants → infra → service → controller → bindings/callers)
3. Each section lists **specific files** to create or modify
4. Follow project conventions from `.cursorrules` (GetX, service/dto/model split, bindings, localization, etc.)
5. Call out **callers to update** when renaming methods or moving hooks
6. Note **idempotency / duplicate calls** if init runs multiple times at startup
7. Separate **Out of scope** explicitly so the user can promote items later

**Todo frontmatter** (required in plan file):

```yaml
---
name: Short feature title
overview: One sentence
todos:
  - id: kebab-case-id
    content: Actionable task
    status: pending
isProject: false
---
```

### Step 6 — Handoff

Tell the user:

- Requirement path (for their edits)
- Plan path (for review/approval)
- Any assumptions or blockers (e.g. remote DB table must exist)
- Suggested test plan checklist

When the user says **implement the plan**, execute todos in order; mark `in_progress` / `completed`; do not recreate todos.

## Requirement vs plan content

| Requirement (user) | Plan (agent) |
|--------------------|--------------|
| What & why in plain language | How, mapped to codebase |
| Bullet steps, optional SQL/schema | File paths, method names, DI wiring |
| May be incomplete | Fills gaps from exploration |
| Stable intent | Actionable tasks + test plan |
| User edits freely | Updated when re-planning from new requirement |

When the user updates the requirement file, **re-read it** and **update the plan** (or create a new plan version) — do not overwrite their requirement.

## Example (user device after login)

**Requirement** (`.cursor/plans/requirements/user-device-after-login.md`):

- Create user device after login
- `SettingController`: `SecureStorageService`, `setUpDeviceId`, rename `loadSettings` → `init`
- `upsertUserDevice` when logged in; upsert by `device_id` + `user_id`
- SQL for `user_devices` table

**Plan additions** (agent derived):

- Scope: FCM null for now; migration out of scope
- Flow: `GlobalController.init` → `SettingController.init` (no LoginController change)
- Tasks: supabase constants → secure storage → `UserDeviceService` → controller → update callers
- Test plan: fresh install UUID, login upsert, re-login idempotency, cold start, logged-out

See [example-user-device.md](example-user-device.md) for the full split.

## Anti-patterns

- Do not put implementation file paths or todos in the requirement file
- Do not implement code while in plan-only mode
- Do not ask more than 2 questions at once unless the user invites broader scoping
- Do not create a third duplicate plan location — keep plans under `.cursor/plans/`
- Do not paraphrase the user's requirement bullets when saving the requirement file

## Templates

- [requirement-template.md](templates/requirement-template.md)
- [implementation-plan-template.md](templates/implementation-plan-template.md)
