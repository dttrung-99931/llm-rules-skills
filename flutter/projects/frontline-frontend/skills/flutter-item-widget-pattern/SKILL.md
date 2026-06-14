---
name: flutter-item-widget-pattern
description: Guides composing new Flutter widgets from enums and repeated Item children—enum extensions for labels, map/mapList instead of duplicated widgets, XXXItem naming, and encapsulating selection styling inside Items. Use when creating or refactoring widgets that render lists, rows, or multiple similar segments (tabs, toggles, cards from an enum, settings rows).
disable-model-invocation: true
---

# Flutter Item widget pattern (enum-driven UI)

Use when **adding or refactoring a widget** that builds **many similar children** (`Column`, `ListView`, `Row` of segments, etc.).

## 1. Enum owns presentation helpers

- Put **`String getTitle(BuildContext context)`** (and similar helpers) on an **`extension` on the enum**, using `context.forceL10n` / `AppLocalizations`, not hard-coded strings in the parent.
- Keep the enum (+ extension) in a **small dedicated file** when it grows beyond a single screen; export from a barrel (`export '…';`) if the team standard is one import for consumers.

## 2. One source list → map to Items (no copy-paste)

- Prefer **`[Enum.a, Enum.b, …].mapList((x) => _FooItem(...))`** (`package:shared/helpers/extensions/list_extension.dart`) or **`.map(...).toList()`** — **do not** duplicate the same child widget twice for each option.
- Parent passes **identity + callbacks + minimal state** (e.g. current value, `onSelected(Enum)`); **not** a full duplicate subtree per branch.

## 3. Name repeated child widgets `…Item`

- Private prefix when internal: **`_TabItem`**, **`_FilterItem`**, **`_SettingsRowItem`**, etc.
- One **Item** = one row/segment/card template; the parent only **maps** enum (or model) list to Items.

## 4. Item encapsulates its own “selected” UI logic

- Prefer **`Item(selected: bool, …)`** (plus **`onTap`**, and the **enum/model identity** if needed).
- **Inside** the Item: derive **`backgroundColor`**, **`foregroundColor`**, borders, typography weight, etc. from **`selected`** (and theme / `colorFoundation`), **not** from the parent passing five color/decoration props.
- Parent should **not** drill down `selectedFg`, `unselectedFg`, `backgroundColor` unless there is a **real** need to override theme (rare).

## 5. Layout glue (Row / Column / spacing)

- Use **`Row.spacing`** / **`Column.spacing`** when available instead of manual **`insertBetween`** spacers, unless you hit typing or layout constraints.
- Use **`Expanded`** only when children should **share space**; use **intrinsic width** when segments should **shrink-wrap** (e.g. trailing tab group).

## 6. Localization

- Add **ARB** keys for user-visible strings; run **`flutter gen-l10n`** in `shared` after editing **`shared/lib/l10n/app_en.arb`**.

## Anti-patterns

- Duplicating two nearly identical subtrees for two enum values.
- Putting localization switches **only** in the parent instead of **`enum.getTitle(context)`**.
- **`_TabItem(backgroundColor: …, textColor: …, borderColor: …)`** when **`selected: bool`** would let the Item own the palette.

## Minimal shape

```dart
Column(
  spacing: 8.h,
  children: MyThing.values.mapList((value) {
    final selected = current == value;
    return _ThingItem(
      value: value,
      selected: selected,
      onTap: () => onChanged(value),
    );
  }),
);
```

Inside **`_ThingItem`**, map **`selected`** → colors and typography from **`colorFoundation`** / **`Theme`**.
