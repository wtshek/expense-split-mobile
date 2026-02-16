# Plain Back Button ViewModifier

## Problem
Default iOS back button renders with a translucent glass circle background due to `configureWithTransparentBackground()` in the app init. Some screens already have manual plain back buttons, others show the glass style.

## Solution
A reusable `PlainBackButton` ViewModifier that hides the default back button and adds a plain chevron.left toolbar button.

## API
```swift
.plainBackButton()                                    // default dismiss
.plainBackButton { customDismiss() }                  // custom action
.plainBackButton(accessibilityId: "custom_back")      // custom a11y id
```

## Screens
- GroupDetailView — add `.plainBackButton()`
- GroupTransactionsView — add `.plainBackButton()`
- AddExpenseView — refactor manual back button to `.plainBackButton()`
- ManageCategoriesView — refactor manual back button to `.plainBackButton()`

## Styling
- Icon: `chevron.left`, size 18, weight semibold
- Color: `ColorTokens.textPrimary`
- Default accessibility identifier: `back_button`
