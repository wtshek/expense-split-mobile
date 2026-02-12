import XCTest

final class TabNavigationE2ETests: E2ETestBase {

    @MainActor
    func testTabNavigation() throws {
        try launchAndLogin()

        // Home tab is selected by default
        let dailyView = app.scrollViews["expenses_daily_view"]
        XCTAssertTrue(dailyView.waitForExistence(timeout: 5), "Home/expense list should be visible after login")

        // Navigate to Stats
        navigateToTab("stats")
        let comingSoon = app.staticTexts["Coming soon"]
        XCTAssertTrue(comingSoon.waitForExistence(timeout: 5), "Stats placeholder should appear")

        // Navigate to Groups
        navigateToTab("groups")
        let groupsTitle = app.navigationBars["Groups"]
        XCTAssertTrue(groupsTitle.waitForExistence(timeout: 5), "Groups view should appear")

        // Navigate to Settings
        navigateToTab("settings")
        let settingsTitle = app.navigationBars["Settings"]
        XCTAssertTrue(settingsTitle.waitForExistence(timeout: 5), "Settings view should appear")

        // Navigate back to Home
        navigateToTab("home")
        XCTAssertTrue(dailyView.waitForExistence(timeout: 5), "Home view should reappear")

        // FAB opens Add Expense
        navigateToTab("addExpense")
        let saveButton = app.buttons["addexpense_save_button"]
        XCTAssertTrue(saveButton.waitForExistence(timeout: 5), "Add expense sheet should appear")
    }
}
