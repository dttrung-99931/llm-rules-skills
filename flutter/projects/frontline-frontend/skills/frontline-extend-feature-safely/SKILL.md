---
name: frontline-extend-feature-safely
description: >-
  Extends existing Flutter feature modules with additive changes that avoid
  altering current behavior: new files, new events/handlers, composition, and
  narrow wiring; does not refactor or “clean up” existing code unless the user
  explicitly asks. Use when adding capability to an existing feature, touching
  legacy flows, or when the user wants zero regression risk on current logic.
---

# Frontline: extend an existing feature without breaking it

## Default stance

When adding something **new** to an **existing** feature:

1. **Preserve existing behavior** — Current users and flows must behave as before unless the product explicitly requires a behavior change.
2. **Prefer additive solutions** — New types, new files, new routes, new BLoC events/states/handlers, new use cases, new widgets composed alongside old ones.
3. **Do not “fix” existing code** because it looks messy, duplicated, or suboptimal. Cosmetic or structural cleanup is **out of scope** for this workflow and can cause regressions.

## Allowed patterns (low blast radius)

- Add **new** Dart files next to existing ones following the same module layout (`frontline-feature-implementation` skill).
- Extend BLoC/Cubit with **new events and handlers**; add fields to state only when additive and defaults keep old UI paths unchanged.
- Add **new branches** (e.g. `if (newFlag) { ... } else { existing path }`) where the default path matches previous behavior.
- **Compose**: wrap existing widgets/screens in a parent, or add sibling tabs/sections, instead of rewriting internals.
- Add **new endpoints, DTOs, mappers** without changing mapping for old fields unless required.

## Avoid (unless the user explicitly requests it)

- Renaming public APIs, routes, or event names used elsewhere.
- Merging or splitting existing classes “for clarity.”
- Changing conditions, default values, or ordering in existing logic to “simplify.”
- Broad formatting-only edits in large files (noise + merge risk).
- Replacing shared abstractions used by multiple features without a dedicated migration plan.

## When existing files must be touched

Keep edits **minimal and surgical**:

- One clear purpose per change (e.g. register a new route, dispatch one new event, add one optional parameter with a safe default).
- **Do not** refactor surrounding code in the same edit.
- Prefer **optional named parameters** and **backward-compatible** defaults so callers do not need mass updates.

## Escalate to the user first (do not silently “fix”)

If you discover issues that are **severe** if left as-is, **stop and report** before changing behavior. Examples:

- Probable **data loss**, **security** issues (authz, injection, secrets), or **corruption** of persisted data.
- **Crash** or guaranteed failure on common paths.
- **Incorrect financial or legal** outcomes.

Describe the risk briefly, where you saw it, and suggest options (leave as-is, separate ticket, or minimal guarded fix with explicit approval). **Do not** bundle unrelated fixes into a feature extension PR without user consent.

## Verification mindset

- Ask: “Could this change alter output or side effects for **existing** inputs?” If yes, narrow the change or split into explicit product-approved behavior change.
- Favor tests or manual checks for **old paths** when the touched area is sensitive (same as team practice).

## Relation to other skills

- New greenfield areas: see `frontline-feature-implementation`.
- This skill applies when **modifying or building on** code that already ships behavior users rely on.
