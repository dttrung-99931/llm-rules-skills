---
name: frontline-feature-implementation
description: >-
  Implements new Flutter features in the frontline monorepo by mirroring an
  existing feature module’s folder layout, naming, BLoC/repository patterns, and
  UI style; prefers reusing `shared` widgets and helpers before adding
  feature-local UI. Use when adding screens or flows under `features/`, wiring
  routing/DI, or when the user asks to follow existing structure and reuse shared
  components.
---

# Frontline: implement features like existing code

## When this applies

Use this workflow for **new work inside `features/<feature>/`** (screens, blocs, repos, APIs). For one-off edits in a single file, skip boilerplate sections that do not apply.

## 1. Pick a template feature

Before writing new files:

1. Identify the **closest existing feature** (same domain: lists, detail, forms, filters, etc.).
2. Open that feature’s `lib/src/` tree and mirror:
   - folder names (`data/`, `domain/`, `presentation/`, `injection/`, `dependencies/`, routing files);
   - file naming (`*_bloc.dart`, `*_repository_imp.dart`, `*_usecase.dart`, `*_mapper.dart`, etc.);
   - how **tablet / landscape** variants are split if the template does.

Do not invent a new layout if a sibling feature already shows the pattern.

## 2. Layer checklist (typical)

Align with the chosen template; only add layers the feature needs.

| Layer | Common locations | Notes |
|-------|------------------|--------|
| Data | `data/model/`, `data/mapper/`, `data/repository/`, `data/service/api/` (or `local/`) | DTOs, JSON, mappers, repository implementations |
| Domain | `domain/entity/`, `domain/repository/` (abstract), `domain/usecase/` | Entities, contracts, use cases |
| Presentation | `presentation/bloc/`, `presentation/ui/`, `presentation/widget/`, `presentation/routing/` | BLoC/Cubit, screens, feature widgets |
| Cross-cutting | `injection/`, `dependencies/`, `module_interface` usage | DI registration; shared contracts live in `module_interface` when needed |

Match **import style**, **freezed/json_serializable** usage, and **repository suffixes** (`*_imp`) to the template feature.

## 3. Reuse `shared` first

Package: `shared` (see `shared/lib/`).

1. **UI**: Prefer `shared/lib/ui/` — atoms (`ui/atom/`), moleculars (`ui/moleculars/`), adaptive/dialog patterns, tokens/foundations for colors and sizing.
2. **Infra**: Use `shared/lib/helpers/` (REST base types, BLoC helpers, exceptions, mappers) and `shared/lib/utils/` where applicable.
3. **Before adding a new button, text field, dialog, list footer, or shimmer**: search `shared/lib/ui` for an existing component.

**Rule**: If something is **generic** (buttons, inputs, validation, loading/error shells), it belongs in `shared` only when the team expects reuse across features; otherwise keep it in the feature but **compose** from shared atoms.

## 4. Scope and style

- **Minimal diff**: Only add files and wiring required for the feature; avoid drive-by refactors in unrelated modules.
- **Consistency**: Match naming, spacing, and widget composition of the template feature and nearby screens.
- **Localization**: Follow how the template feature uses l10n (`shared` or feature `l10n` as existing code does).
- **Codegen**: After new `@freezed`, `json_serializable`, or injectable annotations, run the same **build_runner** / melos scripts the repo uses for that package (see root `melos.yaml`).

## 5. Verification

- [ ] Structure matches a chosen reference feature, not an ad-hoc layout.
- [ ] Domain/data/presentation boundaries match the template.
- [ ] Shared widgets/helpers considered before duplicating UI or HTTP plumbing.
- [ ] Routing and DI updated wherever the template feature registers routes/bindings.
- [ ] Analyzer/tests run for the touched package if that is project practice.

## Optional deep dive

If a feature is **large** (many screens, shared subflows), read two reference features’ `presentation/routing/` and `injection/` side by side before adding new registration points.
