---
name: {Short feature title}
overview: {One sentence — what will be built and main trigger/hook}
todos:
  - id: {task-slug-1}
    content: {First actionable task}
    status: pending
  - id: {task-slug-2}
    content: {Second task}
    status: pending
isProject: false
---

# {Feature title}

## Scope (confirmed)

- **{Decision area}:** {choice and rationale}
- **{Decision area}:** {choice}

## Assumptions

- {Only if user did not confirm — e.g. remote table already exists}

## Flow

```mermaid
sequenceDiagram
    participant A as {EntryPoint}
    participant B as {Component}
    A->>B: {Action}
```

## Current codebase notes

- {Existing files/patterns to reuse — with paths}
- {Gaps found during exploration}

## 1. {First work area}

{What to add/change}

Files:

- [`path/to/file.dart`](path/to/file.dart) — {change}

## 2. {Second work area}

...

## Out of scope

- {Deferred items — user can move to requirement later}

## Test plan

1. {Manual verification step}
2. {Edge case}
