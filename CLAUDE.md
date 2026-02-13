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

## Unit Testing (`splitwise 2.0Tests/`)

Uses **Swift Testing** framework (`import Testing`, `@Test`, `#expect()`).

**Structure**: Tests are plain structs (not classes). Use `@testable import splitwise_2_0`.

**Test categories**:
- **Token tests** (`DesignSystem/`): Validate exact values via property assertions. Color tests use `UIColor` with RGB tolerance of 0.01.
- **Component tests** (`DesignSystem/`): Validate configuration structs and style enums, not UI rendering (e.g., `BMButtonStyle.primary.config`).
- **ViewModel tests** (`Auth/`, `AddExpense/`, `Groups/`, etc.): Mark struct with `@MainActor`. Use a `makeViewModel()` factory that injects mock services. Test async methods with `async`/`await`.
- **Service tests** (`Services/`): Test mock service behavior — call counts, tracked arguments, and `shouldThrow` toggling.
- **Model tests** (`Models/`): Validate model properties, computed values, and encoding/decoding.

**Mock pattern**: Protocol-based services with mock implementations. Mocks track call counts (`signInWithEmailCallCount`), last arguments (`lastSignInEmail`), and have a `shouldThrow` flag to simulate errors.

**Conventions**:
- One assertion per test method
- Descriptive test names: `testSignInSetsErrorOnFailure`, `testDefaultEmailIsEmpty`
- Use `MARK:` comments to group related tests (Defaults, Validation, Sign in, etc.)

## E2E Testing (`splitwise 2.0UITests/`)

Uses **XCTest UI testing** framework (`XCUIApplication`, `XCUIElement`).

**Structure**: Tests are `XCTestCase` subclasses. All test methods must be `@MainActor` and `throws`.

**Setup pattern**:
- Set `continueAfterFailure = false` in `setUpWithError()`
- Launch app with `--ui-testing` argument via `app.launchArguments`
- Pass env vars (`SUPABASE_URL`, `SUPABASE_ANON_KEY`) via `app.launchEnvironment`
- Each test launches the app fresh with `app.launch()`

**Element selection**: Use accessibility identifiers with `screen_element_type` naming (e.g., `login_email_field`, `login_continue_button`). Query via `app.textFields["id"]`, `app.buttons["id"]`, `app.secureTextFields["id"]`, `app.staticTexts["text"]`, `app.alerts["title"]`.

**Assertions**: Use `waitForExistence(timeout:)` for the first element to ensure the screen loads, then `.exists` and `.isEnabled` for subsequent checks. Use `XCTAssertTrue` / `XCTAssertFalse`.

**Interactions**: `tap()` and `typeText()` for user input.

**Skippable tests**: Use `XCTSkipIf` for tests requiring real credentials (e.g., `E2E_TEST_EMAIL`, `E2E_TEST_PASSWORD` env vars).

**Base class**: All E2E tests inherit from `E2ETestBase` which provides shared setup, `launchAndLogin()`, and `navigateToTab()` helpers.

**Simulator**: Use device ID `10442DE3-146C-4ACF-AD72-AF53BC243753` (iPhone 17 Pro). Always use `-parallel-testing-enabled NO` for single-simulator runs.

### E2E Rules

- **HStack + `.onTapGesture` is invisible to XCTest** — Must use actual `Button` views for elements to be findable/tappable in UI tests
- **`.accessibilityIdentifier()` at call site goes on the wrapper view** — For custom components like `BMSecureTextField`, the identifier lands on the outer VStack, not the inner SecureField/TextField. Pass identifier as a component parameter (e.g., `accessibilityId`) and apply it directly on the input field inside
- **iOS password autofill hijacks SecureField input in UI tests** — Auto-suggests strong passwords, replacing typed text. Breaks password-matching tests. Avoid writing E2E tests that type into multiple SecureFields and compare values
- **`.buttonStyle(.plain)` + `Spacer()` = untappable center in XCTest** — XCTest `.tap()` sends a synthetic tap at the center of the element's accessibility frame. With `.buttonStyle(.plain)`, only visible content (text, images) is part of the hit area — `Spacer()` regions are transparent and taps fall through to the ScrollView. The app works fine when tapped manually (you naturally tap on visible text), but XCTest consistently misses because it targets the center. **Fix:** Add `.contentShape(Rectangle())` on the button's label content so the entire padded area registers as tappable
- **xcodebuild parallel testing spawns multiple simulator clones** — Use `-parallel-testing-enabled NO`
- **Simulator names can be ambiguous** — Use specific device IDs when duplicate simulator names exist

## Conventions

- TDD: write/update tests before implementation code
- All design tokens are enums with static properties (not classes or structs)
- Component styles use nested enums mapping to configuration structs
- Do not use section separator comments like `// ====== SECTION ======`
- All SwiftUI views must include a `#Preview` block with mock data
