# Theme Architecture

> This document defines the permanent theming architecture for the project.
> Every current and future screen, widget, dialog, bottom sheet, and reusable component must follow these rules.

---

# 1. Theme Philosophy

The application supports two visual themes only.

• Light Theme
• Dark Theme

Light Theme is the default application theme.

Dark Theme is enabled manually by the user from the application's settings.

The application DOES NOT follow the operating system theme.

Theme selection must remain consistent across the entire application.

No screen or widget may implement its own custom theme logic.

---

# 2. Single Source of Truth

All application themes must be defined only inside

lib/core/theme/app_theme.dart

This file contains

AppTheme.lightTheme

AppTheme.darkTheme

No additional theme files should be created unless the architecture changes significantly.

---

# 3. AppColors

Every application color must exist inside

lib/core/constants/app_colors.dart

No UI code may contain

Colors.white

Colors.black

Colors.grey

Colors.red

Color(...)

except:

• Brand colors
• Images
• SVG assets
• Temporary shimmer placeholders

If a new design introduces a color,

Add it to AppColors first.

Then use it everywhere.

---

# 4. Theme-aware UI

Every widget must obtain colors from

Theme.of(context)

Never from hardcoded values.

Preferred sources

Theme.of(context).colorScheme

Theme.of(context).textTheme

Theme.of(context).dividerColor

Theme.of(context).iconTheme

Theme.of(context).cardTheme

Theme.of(context).inputDecorationTheme

Theme.of(context).navigationBarTheme

Theme.of(context).bottomSheetTheme

Theme.of(context).dialogTheme

Theme.of(context).snackBarTheme

Widgets must automatically adapt when the active theme changes.

No widget should contain light-theme-only styling.

---

# 5. Text Architecture

Typography must be centralized.

Font Family

Poppins

must be declared globally inside AppTheme.

Widgets must not specify

fontFamily: 'Poppins'

Text should inherit the application's typography automatically.

Text colors must come from

Theme.of(context).textTheme

or

Theme.of(context).colorScheme

Never from AppColors.textPrimary.

Never from AppColors.darkTextPrimary.

Never from Colors.black.

Never from Colors.white.

---

# 6. AppTextStyles

AppTextStyles defines

font size

font weight

letter spacing

line height

It must NOT define colors.

Example

Correct

Title
18
Bold

No color

Wrong

Title
18
Bold
AppColors.textPrimary

Every text style must receive its color from the active theme.

---

# 7. Icons

Icons must use

Theme.of(context).colorScheme

or

IconTheme

Never

Colors.white

Colors.black

unless required by the brand.

---

# 8. Buttons

Buttons must inherit from

ElevatedButtonTheme

OutlinedButtonTheme

TextButtonTheme

defined inside AppTheme.

Widgets should not redefine button colors unless necessary.

---

# 9. Cards

Cards must inherit

CardTheme

Background

Border

Elevation

Radius

must come from the theme.

---

# 10. Inputs

Every TextField

TextFormField

Search Field

Dropdown

must inherit

InputDecorationTheme

from AppTheme.

No custom borders unless required.

---

# 11. Dialogs

Dialogs

Bottom Sheets

SnackBars

Navigation Bars

must inherit the shared theme.

Never build separate dark versions.

---

# 12. Images

Images remain unchanged.

Do not recolor photographs.

SVG icons may use theme colors when appropriate.

---

# 13. Brand Colors

Brand colors remain identical in both themes.

Primary Blue

Emergency Red

Rating Gold

Logo Colors

must never change.

Only surrounding surfaces adapt.

---

# 14. Development Rules

Every new screen must be verified in

Light Theme

Dark Theme

before it is considered complete.

Every reusable widget must support both themes automatically.

No future feature should require a separate dark mode implementation.

---

# 15. Refactoring Existing Screens

Existing screens should be migrated gradually.

Whenever a screen is modified,

it must be updated to become fully theme-aware.

Avoid large-scale theme-only refactors unless specifically planned.

Every modified screen must leave the codebase in a better state than before.

---

# 16. Theme Persistence

Theme selection must be stored locally.

The user's selected theme must persist across application restarts.

Future implementations must preserve this behavior.

---

# 17. Architecture Rule

There must always be a single source of truth for:

Colors

Typography

Buttons

Cards

Inputs

Dialogs

Navigation

Theme switching

No widget may override these standards unless explicitly required by the design system.