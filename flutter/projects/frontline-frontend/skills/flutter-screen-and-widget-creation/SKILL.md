---
name: flutter-screen-and-widget-creation
description: Defines how to add Flutter screens and feature widgets in this repo—BlocProvider at route, AdaptiveLayout with Params + Mobile/Tablet, presentation/widget layout (lists with InfinityListView, row Items, AppTable, BlocConsumer wrappers, search fields), naming, and foundations (colorFoundation, TypographyFoundation, ScreenUtil). Use when creating screens or splitting UI like model_inventory. For enum-driven repeated rows, also load flutter-item-widget-pattern.
disable-model-invocation: true
---

# Flutter feature screens and widgets (repo conventions)

Use when **adding or refactoring UI** in a feature package (pattern refined from `model_inventory`).

## Related skill

- **Enum-driven lists, `…Item` widgets, mapList**: see [flutter-item-widget-pattern](../flutter-item-widget-pattern/SKILL.md).

## 1. Screen entry (`*Screen`)

- When the route must **provide a BLoC**, wrap the screen subtree (often the **`AppScaffold`** body or the whole scaffold) with **`BlocProvider<…>(create: (_) => getIt<…>(), child: …)`** — **do not** use **`BlocMixin`** for provider wiring.
- Keep the screen **thin**: **`initState`** / callbacks that talk to bloc or navigation only; **`build`** wires **`AppScaffold`** + **`AdaptiveLayout`** + shared params object—avoid large widget trees in the screen file.
- Use **`PopScope`** / **`SafeArea`** only when the flow requires it (same as existing siblings).

## 2. Adaptive split (mobile / tablet)

1. **`{Feature}AdaptiveParams`** — plain data class holding **`VoidCallback`**s and flags (e.g. `isFilterActive`) passed into both layouts. Build it in the screen’s **`build`** from bloc/state.
2. **`abstract class {Feature}Adaptive extends StatelessWidget`** — holds **`final {Feature}AdaptiveParams params`**; concrete layouts extend this.
3. **Concrete layouts**: **`{Feature}Mobile`** and **`{Feature}Tablet`** (or project naming for breakpoints), each **`extends {Feature}Adaptive`**, **`const …({super.key, required super.params})`**.
4. **`AdaptiveLayout`** in the screen:
   - **`mobileLayout: …Mobile(params: params)`**
   - **`tabletLandscapeLayout: …Tablet(params: params)`** (or the pair your feature uses).

Filenames mirror classes: e.g. `model_inventory_adaptive.dart`, `model_inventory_mobile.dart`, `model_inventory_tablet.dart`.

## 3. Where code lives

| Layer | Responsibility |
|-------|----------------|
| **`presentation/ui/<feature>/…/*_screen.dart`** | Route, **`BlocProvider`** when needed, params, **`AdaptiveLayout`** |
| **`presentation/ui/<feature>/…/*_adaptive.dart`** | Params + abstract adaptive base |
| **`presentation/ui/<feature>/…/*_mobile.dart` / `*_tablet.dart`** | Layout-only composition |
| **`presentation/widget/<feature_area>/`** | Reusable blocks (lists, tables, section headers, bloc builders tied to this feature) |

Subfolders under **`widget/<feature>/`** group by concern (`group_list/`, `filter/`, `search/`) when it mirrors the UI domain.

## 4. Naming

- **Files**: **snake_case** matching the primary public widget (`model_inventory_model_group_list.dart` → `ModelInventoryModelGroupList`).
- **Classes**: **PascalCase**; prefix with the **feature** when it is feature-specific (`ModelInventoryOverviewWidget`, `ModelInventoryGroupsBlocBuilder`).
- **Screens**: **`{Feature}{Subflow}Screen`** (e.g. `ModelInventorySearchScreen`).
- **Private helpers**: leading **`_`** only when truly file-private; prefer **feature-prefixed public names** in **`widget/`** so tests and siblings can reuse.

## 5. Composition and BLoC

- Prefer named **`…BlocBuilder`** / **`…BlocConsumer`** widgets under **`presentation/widget/`** when the same subtree is reused (e.g. mobile vs tablet) or **BlocConsumer** logic (below) would clutter the adaptive file.
- **`BlocConsumer<Bloc, State>`** pattern used in model_inventory:
  - **`listener`**: when **`state is …ErrorState`** (or equivalent), call **`TopNotificationUtil.instance.showErrorSnackBar`**.
  - **`builder`**: **`LoadingState`** → **`AppLoading.loadMore()`** (or project loading widget); if state is **not** the expected typed slice → **`emptyWidget`** (`shared/constants`); else **`required Widget Function(TypedState) …Builder`** callback builds the real subtree (groups vs flat list can be **separate** wrapper widgets with different **`TypedState`**).
- Pass **data + callbacks** into list/table/overview widgets; **`context.read<Bloc>()`** in focused widgets is OK when dispatching from **`onChanged`** / buttons (e.g. search field).

## 6. Sub-widgets: list, item, table, and siblings (`model_inventory`)

- **`{Feature}List` (scrollable section)**  
  - **`Column`**: optional **total / summary header** (`TypographyFoundation.subtitleMedium`, default padding e.g. **`15.r`** with tighter bottom) + **`Expanded`** + shared **`InfinityListViewV2<Entity>`** (`itemBuilder` → **`{Feature}Item`**).  
  - Constructor carries **data + pagination**: **`items`**, **`total`**, **`onLoadMore`**, **`canLoadMore`**, **`notFoundText`**, plus optional **`totalHeaderBuilder`**, **`totalHeaderPadding`**, **`notFoundAlignment`**. No bloc inside the list—parent or bloc wrapper supplies state.

- **`{Feature}Item` (one row / card)**  
  - **`StatelessWidget`**; prefer **positional** main model: **`const ModelInventoryItem(this.item, {super.key})`**.  
  - **`Container`** / **`BoxDecoration`** with **`ColorFoundation`** / **`colorFoundation`**, padding **`~15.r`**, **`Column`** with title (**`TypographyFoundation.bodyL`** + weight), **`StatusContainer`** for chips, **`TitleValueWidget`** for label/value lines—reuse shared atoms.

- **`{Feature}Table` (tablet / wide, same domain as list)**  
  - Mirror the **list contract** where it makes sense: same **`items`**, **`onLoadMore`**, **`canLoadMore`**, **`total`**, **`notFoundText`**, optional header builders—implemented with **`AppTable<Entity>`**, **`AppTableColumn`** + **`AppTableCell.text`** / **`semiboldText`**, **`flex`** per column. **`Container`** **`margin`** (e.g. **`10.r`**) around the table when the design calls for inset.

- **Accordion / grouped list** (e.g. **`ModelInventoryModelGroupList`**)  
  - Empty: **`Center`** + **`Text`** from **`context.forceL10n`**.  
  - Section title often **`…toUpperCase()`** + **`TypographyFoundation`**.  
  - **`ListView.separated`** + **`CustomExpansionTile`**; nested rows in a **private** widget (**`_VariantList`**) with **`Divider`** between entries; **file-level** **`key` helper** (e.g. **`'{name}|{code}'`**) for expand/collapse identity.

- **Overview / metric strip** (e.g. **`ModelInventoryOverviewWidget`**)  
  - **`Row(spacing: …)`** + **`Expanded`** children; extract repeated cards as **`_…Card`** private widgets; **`ColorToken.surface`**, light **`BoxShadow`**, labels **`toUpperCase()`** where spec matches.

- **Search field**  
  - **`StatefulWidget`** when a **`TextEditingController`** is owned locally (**`dispose`** in **`State`**). **`ColoredBox`** + **`AppSearchTextField`**; **`onChanged`** → **`context.read<…Bloc>().add(…)`**.

## 7. Visual and layout style (match existing features)

- **Scaffold**: **`AppScaffold`**, **`CustomAppBar.standard(…)`**, backgrounds from **`colorFoundation`** (e.g. **`offWhite`**).
- **Typography**: **`TypographyFoundation`** (e.g. **`bodyMediumSemiBold`**, **`bodyRegular`**); section titles may use **`.toUpperCase()`** where product copy does.
- **Spacing / radius**: **`flutter_screen_util`** — **`10.r` / `15.r`** padding, **`8.h` / `15.h` / `20.h`** vertical gaps, **`4.r`** corners where cards/tiles use that radius.
- **Columns / rows**: prefer **`Column(spacing: …)`** / **`Row(spacing: …)`** when available instead of many **`SizedBox`** only children.
- **Shared atoms**: reuse **`SearchFilterTopMenu`**, **`TitleValueWidget`**, **`StatusContainer`**, expansion/list primitives from **`shared`**, **before** duplicating.

## 8. Localization

- User-visible strings: **`context.forceL10n`** / ARB in **`shared`**; follow team **`flutter gen-l10n`** workflow after ARB edits.

## Checklist (new flow)

- [ ] Screen: **`BlocProvider`** at screen level if needed, params object, **`AdaptiveLayout`**
- [ ] **`{Feature}Adaptive` + Mobile/Tablet** files for responsive UI
- [ ] Heavy UI and **`BlocConsumer`** wrappers in **`presentation/widget/<feature>/`**; lists/items/tables split as above
- [ ] **`colorFoundation` / `TypographyFoundation` / `.r` `.h` `.w`** consistent with neighbors
- [ ] Repeated enum/list segments: apply **flutter-item-widget-pattern**
