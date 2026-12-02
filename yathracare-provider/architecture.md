> **This document is the definitive architecture prompt for this project.**
> All future development MUST follow these rules without exception.

---

## 1. Project Architecture

This project follows a **Feature-Based Clean Architecture** inspired by the **TMM project**.

```
lib/
├── main.dart
├── core/                          # Shared, cross-cutting concerns
│   ├── auth/                      # AuthSession (token management)
│   ├── config/                    # App-wide config (router, env, keys)
│   ├── constants/                 # AppColors, AppIcons, AppImages, AppTextStyles
│   ├── network/                   # ApiConstants, ApiEndpoints, DioClient
│   ├── theme/                     # AppTheme (ThemeData)
│   └── widgets/                   # Shared reusable widgets (buttons, fields, toasts, etc.)
│
└── features/                      # Feature modules (one per business domain)
    └── <feature_name>/
        ├── data/                  # Repository + models (API communication layer)
        │   ├── <feature>_repository.dart
        │   └── models/
        │       └── <model>.dart
        ├── presentation/          # UI layer
        │   ├── screens/           # Full page screens
        │   │   └── <screen>.dart
        │   └── widgets/           # Feature-specific reusable widgets
        │       └── <widget>.dart
        └── providers/             # Riverpod providers (state management)
            └── <feature>_providers.dart
```

---

## 2. Rules — NEVER Break These

### 2.1 Folder & File Structure
- **One feature = one folder** inside `features/`.
- Every feature MUST have `data/`, `presentation/`, and `providers/` sub-folders.
- Screens go in `presentation/screens/`. Feature-specific widgets go in `presentation/widgets/`.
- Shared widgets that are used across 2+ features MUST go in `core/widgets/`.
- Models go in `data/models/`. Repository goes directly in `data/`.

### 2.2 Constants & Theming
- **ALL colors** must be defined in `core/constants/app_colors.dart` — NEVER use raw `Color(0xFF...)` or `Colors.xxx` in UI code.
- **ALL icon paths** must be defined in `core/constants/app_icons.dart` — NEVER use raw string paths in UI code.
- **ALL image paths** must be defined in `core/constants/app_images.dart` — NEVER use raw string paths in UI code.
- **ALL text styles** must be defined in `core/constants/app_text_styles.dart` — NEVER create ad-hoc TextStyle objects in UI code.
- Every constant class uses `final class AppX { const AppX._(); ... }` pattern.

### 2.3 State Management
- Use **Riverpod** exclusively. No `setState()` unless absolutely necessary for local widget state (e.g., animations, text controllers).
- Providers go in the feature's `providers/` folder.
- Global/shared providers go in `core/providers/` if needed.

### 2.4 Networking
- Use **DioClient.instance** for ALL API calls.
- API base URL is in `core/network/api_constants.dart`.
- ALL endpoint paths are in `core/network/api_endpoints.dart`.
- Auth token is managed by `core/auth/auth_session.dart` — auto-injected via Dio interceptor.
- Repositories handle raw Dio calls and return typed models.

### 2.5 Code Quality
- **ZERO duplication**: If any UI pattern repeats 2+ times, extract it into a widget in `core/widgets/` or `feature/presentation/widgets/`.
- **ZERO magic values**: No hardcoded strings, colors, sizes, or paths anywhere in UI code.
- Use `const` constructors wherever possible.
- Use `final` for all local variables and fields.
- Always declare return types explicitly.
- Always use package imports (`import 'package:pos_ranga/...'`), never relative imports.

### 2.6 Naming Conventions
- **Files**: `snake_case.dart` (e.g., `billing_screen.dart`, `product_model.dart`)
- **Classes**: `PascalCase` (e.g., `BillingScreen`, `ProductModel`)
- **Constants**: `camelCase` (e.g., `AppColors.primary`, `AppIcons.add`)
- **Providers**: `camelCase` with descriptive names (e.g., `billingDataProvider`, `heldBillsProvider`)
- **Screens**: Suffix with `Screen` (e.g., `BillingScreen`, `LoginScreen`)
- **Widgets**: Descriptive name, no suffix needed (e.g., `ProductCard`, `BillSummary`)
- **Repositories**: Suffix with `Repository` (e.g., `BillingRepository`, `AuthRepository`)
- **Models**: Suffix with `Model` (e.g., `ProductModel`, `CustomerModel`)

### 2.7 Widget Extraction Rules
- If a widget tree exceeds **80 lines**, consider extracting sub-sections.
- If a widget is used in **2+ places**, it MUST be extracted.
- Feature-specific widgets → `feature/presentation/widgets/`
- Cross-feature widgets → `core/widgets/`
- Every extracted widget should be a `StatelessWidget` with `const` constructor unless it needs local mutable state.

---

## 3. API Architecture coming soon


<!-- - **Base URL**: `https://relaxplzz.in/POS-RANGA`
- **Auth**: Bearer token via Laravel Sanctum (`Authorization: Bearer <token>`)
- **All POS routes** are prefixed with `/api/pos/`
- **Response handling**: Repositories parse JSON, return typed Dart models
- **Error handling**: DioClient interceptor handles 401 globally; feature-level errors handled in repositories -->

---

## 4. Dependencies

| Package | Purpose |
|---|---|
| `flutter_riverpod` | State management |
| `dio` | HTTP client |
| `flutter_secure_storage` | Secure token persistence |
| `flutter_svg` | SVG icon rendering |

---

## 5. Checklist Before Every PR / Feature

- [ ] No raw colors, strings, or text styles in UI code
- [ ] All reusable widgets extracted
- [ ] Feature folder has `data/`, `presentation/`, `providers/`
- [ ] Models have `fromJson()` factory constructors
- [ ] `flutter analyze` passes with zero issues
- [ ] No `print()` statements (use proper logging)
- [ ] All imports are package imports



Preserve the existing Feature-Based Clean Architecture.

When implementing new features or matching the Figma:

• Modify only the Presentation layer if the change is purely visual.
• Modify Providers when UI state or interactions require new state management.
• Modify Repositories only when new API endpoints or data-fetching logic are required.
• Modify Models only when the API response or required data structure changes.
• Modify Services/Core only when shared functionality is introduced or updated.

Never bypass the architecture by placing business logic inside widgets.

Always keep responsibilities within their respective layers.



## Design System

The UI must follow the Figma exactly.

Use the existing design system.

• Colors → AppColors
• Text Styles → AppTextStyles
• Icons → AppIcons
• Images → AppImages
• Theme → AppTheme

Do not introduce new colors, fonts, shadows, spacing values, or border radii unless they are first added to the shared constants.

If Figma introduces a new design token, add it to the appropriate constants file before using it.


Before creating a new widget, search the project for an existing reusable widget.

If a similar widget exists:

• Reuse it.
• Extend it if necessary.
• Do not create duplicate implementations.

Only create a new widget when no suitable reusable component exists.

## API Integration

When integrating an API:

1. Create or update the Model.
2. Update the Repository.
3. Update the Riverpod Provider.
4. Connect the UI.
5. Preserve existing error handling.
6. Preserve loading and empty states.
7. Never perform Dio calls directly from the UI.


## Figma Implementation Workflow

For every screen:

1. Analyze the Figma.
2. Analyze the existing Flutter implementation.
3. List all visual differences.
4. Reuse existing widgets where possible.
5. Update only the required layers.
6. Preserve all existing functionality.
7. Ensure pixel-perfect implementation.
8. Keep responsive behavior.
9. Follow the existing design system.
10. Do not redesign unless explicitly instructed.

https://www.figma.com/design/3uYfM5gWevidKlL3SgzWZd/YATHRA-CARE?node-id=0-1&p=f&t=wvdrC8Oqxc3EJG6Z-0 this is the figma link
## Responsive Layout

Every screen must support:

• Phones
• Tablets
• Landscape

Avoid fixed dimensions where possible.

Prefer:

Expanded
Flexible
LayoutBuilder
MediaQuery
Wrap
AspectRatio

Maintain the exact visual appearance from the Figma while adapting gracefully to different screen sizes.

## UI Development (Before API Integration)

- Build all screens using realistic mock data.
- Do not hardcode data inside widgets; use models and mock repositories.
- Structure the code so the UI is independent of the data source.
- Follow the project's architecture (Clean Architecture/feature-first).
- Implement loading, success, empty, and error states.
- Keep models and repository interfaces API-ready so real API integration only requires replacing the data layer.
- Do not implement API calls until the backend is available.


## API Integration (After Backend is Ready)

- Replace mock repositories with API implementations.
- Keep the UI and business logic unchanged.
- Use the existing models where possible.
- Handle request/response mapping, errors, authentication, and retries.
- Remove mock implementations only after verifying API parity.


Make the entire Flutter app SafeArea compliant. Wrap all top-level screens with SafeArea where appropriate so the UI does not overlap the Android status bar, notch, or bottom navigation/gesture bar. Preserve the existing pixel-perfect Figma layout without adding unnecessary padding or changing spacing. Avoid nested SafeAreas and remove redundant manual padding where applicable. Ensure all screens display correctly across different Android and iOS devices.

<!-- 
For every new screen, widget, dialog, bottom sheet, or reusable component you create, implement it so it fully supports both Light Theme and Dark Theme from the start.

Rules:

Never hardcode colors (Colors.white, Colors.black, Color(...), etc.) unless the color is part of the brand identity or an image/illustration.
Always use Theme.of(context).colorScheme, Theme.of(context).textTheme, or centralized theme constants.
Ensure text, icons, buttons, cards, backgrounds, inputs, dividers, and all interactive elements automatically adapt to the active theme.
All new UI must look correct in both light and dark modes without requiring future refactoring.
Preserve the existing layout, spacing, typography, responsiveness, and animations—only styling should adapt based on the active theme.
Every new UI implementation is considered complete only after it has been verified in both Light and Dark themes.
Build reusable widgets to be theme-aware by default so they can be used anywhere in the app without modification.

This is a mandatory development standard for all current and future UI work. No new UI should introduce hardcoded colors or require a separate dark theme implementation later.
 -->
