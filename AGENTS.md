# Agent Guide for VTeam Cards

Welcome, Agent! This document outlines the rules, guidelines, and philosophical pillars of the VTeam Cards project. Follow these instructions to ensure consistency and quality.

## 🎨 Design Philosophy

### Green Felt Poker Table

The app looks like a card table: green felt with lettering and lines painted on it in yellow, and a dark walnut rail along the top.

- **Colors**: `lib/models/app/app_theme.dart` is the only source. `AppTheme.paint` is the yellow, `paintFaded` its worn version for secondary lines, `cream` the normal text, `feltDark`/`feltShade` the darker felt inside boxes, `rail`/`railDark` the walnut.
- **Paint, not glass**: flat fills and painted outlines. No blur, white borders, glow or drop-shadowed panels.
- **Three line widths, never doubled**: `ConstLayout.strokeS` (1) for quiet lines around information, `strokeM` (2) for every regular line (buttons, dialogs, dividers, grids), `strokeL` (3) for what counts right now (player on turn, focused field, last card changed). One line per box: do not draw a second line inside or around it.
- **Solid paint means "now"**: fill an area with `AppTheme.paint` only for the main action, the chosen option, the player whose turn it is or the leader. Wrap its content in `OnPaint` so text and icons turn dark.
- **Shared pieces** in `lib/widgets/table/`: `FeltBackground`, `WoodRail` (the top toolbar), `TableTitle` (arched lettering), `TableLine` (the curved line), `SuitIcon`, `OnPaint`.
- **Wood**: `assets/images/wood.webp` is a strip of "Wood Table 001" from Poly Haven (CC0, free to ship without credit), toned to walnut. Keep it dark: yellow and cream text must stay at 4.5:1 or more on its lightest grain.
- **Implementation**:
  - Use `MyButtonRectangle` (in `lib/widgets/buttons/my_button_rectangle.dart`) as the foundation for most UI actions.
  - Do **NOT** use standard Material buttons (`ElevatedButton`, `OutlinedButton`, `TextButton`) for primary UI actions unless specifically requested or inside standard dialogs where they fit better.
  - **Preferred Widgets**:
    - `MyButtonRectangle`: Standard button for most actions.
    - `MyButtonRound`: Circular buttons (e.g., for icons).
    - `AppSelectorButtons`: Segmented control for picking one of a few options (e.g., Global | My Tables, game type, language).
    - `MyButtonRectangle.menu`: painted box for the main choices of a screen; `MenuRow`: plain painted row for the secondary ones.

### Text: 5 Shapes × 4 Colors

- All UI text uses one of five semantic widgets from `lib/widgets/text/app_text.dart`:
  `TextHero` (34 bold), `TextTitle` (26 bold), `TextLabel` (20 bold), `TextSubtitle` (18 regular), `TextBody` (16 regular).
  The bold shapes use the painted lettering (`TableFont`, a Latin subset of Rokkitt Bold), the regular ones Roboto.
- Let long text wrap. Do not scale it down to fit: it becomes unreadable on a phone.
- Each takes one of four colors: `TextColor.normal` (default), `muted`, `accent`, `alert`.
- Where a widget needs a `TextStyle` (text fields, rich text, dropdowns), use `appTextStyle(context, TextShape.x, color: TextColor.y)`.
- Do **NOT** write `TextStyle(`, `fontSize:` or `fontWeight:`; `tool/check_font_sizes.sh` fails the build. Only `lib/models/app/text_shape.dart` and the card artwork in `lib/widgets/cards/` are exempt.
- Dividers: always `AppDivider` (`lib/widgets/helpers/app_divider.dart`), never a raw `Divider`; the same check enforces it.
- The debug-only **HIG Styles** screen (avatar sheet, debug builds) shows every shape, color and button style.

### Layout & Spacing

- **No bottom clipping**: `Screen` bodies reach the bottom edge of the screen by default. Scrolling content must pad its end with `Screen.withBottomInset(context, padding)` so the last item scrolls clear of the home indicator; controls pinned at the bottom use the same helper. Only a body of fixed controls (the camera scanner) sets `extendBodyToBottomEdge: false`.

- **Consistency is King**: Use predefined constants for all spacing, sizing, and fonts.
- **Source of Truth**: Constants are organized across multiple files:
  - `lib/models/app/constants_layout.dart` - `ConstLayout` class for layout, spacing, sizing
  - `lib/models/app/constants_animation.dart` - `ConstAnimation` class for animation and visual effects
  - `lib/models/app/constants_card_value.dart` - `ConstCardValue` class for card values and offsets
- **Usage Examples**:
  - `ConstLayout.sizeS`, `sizeM`, `sizeL` for spacing/sizing
  - `ConstLayout.radiusL`, `radiusM` for border radius
  - `ConstAnimation.mutedTextAlpha`, `disabledOpacity` for opacities
  - `ConstCardValue.skyjoMinValue`, `golfJokerValue` for card values

## 🛠️ Code Standards & Quality

### The "No Magic Numbers" Rule

- **Strictly Enforced**: The CI/CD pipeline uses `fcheck` to ban magic numbers.
- **Rule**: Do not use raw numbers (e.g., `16.0`, `44`, `0.5`) directly in widgets.
- **Solution**: Define them in `ConstLayout` or a local `...Constants` class.

### Fibonacci Numbers Only

- **Rule**: All layout values (sizes, padding, margins, heights, widths) **MUST** be Fibonacci numbers (1, 2, 3, 5, 8, 13, 21, 34, 55, 89, 144...).
- **Snap to Closest**: If a design calls for a value like "48" or "100", snap it to the closest Fibonacci number (e.g., 55 or 89).

### Lints & Static Analysis

- **Command**: `flutter analyze` must pass with **zero issues**.
- **Imports**: Remove unused imports immediately.
- **Types**: Always specify types for function parameters and return values.

### Verification Tool

- **Script**: `./tool/check.sh`
- **Mandatory**: This script **MUST** be run before every commit or user review.
- **Strictness**: `fcheck` (magic number detection) warnings are **unacceptable**. The target is **zero warnings**.
- **What it does**: Runs formatting, strict analysis, and `fcheck`.

## 🏗️ Architecture

- **State Management**: Generally uses `setState` for local UI state and `StreamBuilder` for Firebase data.
- **Backend**: Firebase Realtime Database. Logic resides in `lib/models/game/backend_model.dart`.
- **Authentication**: `AuthService` class in `lib/models/app/auth_service.dart`.

## 🚀 Release Process

When asked to prepare a release (patch, minor, or major):

1. **Update Version**:
    - Edit `pubspec.yaml`: Bump `version: x.y.z`.
2. **Update Changelog**:
    - Edit `CHANGELOG.md`: Add a new section `## x.y.z` at the top.
    - List succinct bullet points of changes.
3. **Update Readme**:
    - Check `README.md` for any version-specific references (e.g., Dart SDK version) and update if necessary.

## 🤖 Agent Workflow Checklist

1. **Understand**: Read the file context and `AGENTS.md` (this file).
2. **Plan**: Create an `implementation_plan.md` for complex changes.
3. **Implement**: Make changes. **Use `MyButtonRectangle` for buttons.**
4. **Verify**: Run `./tool/check.sh`. Fix magic numbers.
5. **Refine**: Ensure UI matches the green felt table style.
