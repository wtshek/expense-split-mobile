# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Build & Test Commands

```bash
# Build
xcodebuild -project "splitwise 2.0.xcodeproj" -scheme "splitwise 2.0" -destination "platform=iOS Simulator,name=iPhone 16" build

# Run all unit tests
xcodebuild -project "splitwise 2.0.xcodeproj" -scheme "splitwise 2.0" -destination "platform=iOS Simulator,name=iPhone 16" test

# Run a single test file (example: ColorTokensTests)
xcodebuild -project "splitwise 2.0.xcodeproj" -scheme "splitwise 2.0" -destination "platform=iOS Simulator,name=iPhone 16" -only-testing:"splitwise 2.0Tests/ColorTokensTests" test

# Run UI tests
xcodebuild -project "splitwise 2.0.xcodeproj" -scheme "splitwise 2.0" -destination "platform=iOS Simulator,name=iPhone 16" -only-testing:"splitwise 2.0UITests" test
```

## Architecture

- **SwiftUI** app with no external dependencies
- **Design-system-first** approach: all styling flows through centralized design tokens
- **BM prefix** on all design system components (BMButton, BMCard, BMTextField, BMTabBar)
- Uses Swift Testing framework (`@Test`, `#expect()`) — requires iOS 18+

### Design System (`splitwise 2.0/DesignSystem/`)

**Tokens** (`Tokens/`): Enums with static properties defining all visual constants — colors, typography, spacing, border radius, shadows, animations, icons. No magic numbers in components; everything references tokens.

**Components** (`Components/`): Reusable SwiftUI views that consume tokens. Each component uses enum-based style configuration (e.g., `BMButton.Style.primary`, `BMCard.Style.balance`).

**Extensions**: `View+Shadow`, `View+Typography`, `Color+Hex` provide modifiers and utilities that bridge tokens to SwiftUI views.

### Testing (`splitwise 2.0Tests/DesignSystem/`)

Tests validate token values and component configurations directly (property assertions, not snapshot tests). Color tests use `NSColor` with RGB component tolerance of 0.01.

## Conventions

- TDD: write/update tests before implementation code
- All design tokens are enums with static properties (not classes or structs)
- Component styles use nested enums mapping to configuration structs
- Do not use section separator comments like `// ====== SECTION ======`
- All SwiftUI views must include a `#Preview` block with mock data
