# Project Architecture & UI Rules

## 1. Simplified Clean Architecture
This project uses a Simplified Clean Architecture pattern.
- **No UseCases**: We skip the boilerplate of domain use cases. 
- **Data Layer**: Repositories handle API calls (e.g., using `DioClient`), data mapping, and caching.
- **Request Models**: Create a dedicated model class (e.g., `LoginRequest`) for any POST or PATCH request payload that contains more than 2 properties. Do not pass large inline `Map<String, dynamic>` objects.
- **Presentation Layer**: Controllers (like Riverpod Notifiers) communicate directly with the Repositories, managing the state for the UI.

When creating new features, always structure them into:
- `data/models/`
- `data/repositories/`
- `presentation/controllers/`
- `presentation/pages/`
- `presentation/widgets/`

UI code lives exclusively in the **presentation** layer. Controllers in `presentation/controllers/` are the bridge between UI widgets and repositories.

## 2. Core Principle: Small, Single-Responsibility Widgets
- Never write a `build()` method longer than ~40-50 lines. If a `build()` method is growing, extract a child widget.
- **Prefer widget classes over method extraction.** Do not use `_buildHeader()` methods that return a `Widget`. Extract to a separate `class` instead.
- One widget = one visual responsibility (a card, a list tile, a form field group).
- A screen's top-level `build()` should mostly read as a layout skeleton composed of named child widgets.

## 3. Reusability Rules
- Before writing a new widget, check `shared/widgets/` for something close enough to extend.
- Widgets must accept configuration via constructor parameters (text, colors, callbacks, sizes) — never hardcode values that vary by usage.
- Use `required` named parameters for anything without a sensible default.
- Prefer composition (`child`, `children`) over boolean flags (`isCompact`, `showFooter`).
- Every extracted widget should be usable in isolation.

## 4. Performance & State Hygiene
- Use `const` constructors wherever possible. Extracted widgets make this achievable.
- Keep state as low in the tree as possible. 
- Scope `ConsumerWidget` usage to the smallest widget that actually needs the watched value, not the whole screen.

## 5. Styling & Theming
- No inline hardcoded colors, font sizes, or spacing values. Pull from `AppColors`, `AppTextStyles`, `AppSpacing`, etc.
- Reusable spacing/sizing via constants or an `EdgeInsets` extension, not magic numbers.

## 6. Extracting Widgets Checklist
When extracting a widget, you must:
1. Give it a clear, descriptive name (`SectionHeaderCard`, not `CustomWidget1`).
2. Define an explicit, minimal constructor.
3. Add a short doc comment (`///`) describing what it renders.
4. Place it in `presentation/widgets/` of the feature, or `shared/widgets/`.
5. Replace the original inline code with the new widget call.

## 7. Anti-Patterns to Avoid
- ❌ Deeply nested `build()` methods.
- ❌ `_buildX()` helper methods returning `Widget` inside a screen class.
- ❌ Copy-pasted UI blocks across screens instead of a shared widget.
- ❌ Passing `BuildContext` or `WidgetRef` deep into leaf widgets that don't need them.
- ❌ One giant file containing the screen, dialogs, list items, and form fields.
- ❌ Business logic living inside a widget's `build()` instead of a controller.
