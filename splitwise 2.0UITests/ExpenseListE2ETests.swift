import XCTest

final class ExpenseListE2ETests: E2ETestBase {

    @MainActor
    func testDailyTabSelectedByDefault() throws {
        try launchAndLogin()

        let dailyTab = app.buttons["expenses_daily_tab"]
        XCTAssertTrue(dailyTab.waitForExistence(timeout: 5), "Daily tab should exist")
    }

    @MainActor
    func testDailyViewShowsExpenses() throws {
        try launchAndLogin()

        let dailyView = app.scrollViews["expenses_daily_view"]
        XCTAssertTrue(dailyView.waitForExistence(timeout: 5), "Daily view should be visible")
    }

    @MainActor
    func testMonthNavigation() throws {
        try launchAndLogin()

        let monthLabel = app.staticTexts["expenses_month_label"]
        XCTAssertTrue(monthLabel.waitForExistence(timeout: 5))
        let initialMonth = monthLabel.label

        let prevButton = app.buttons["expenses_prev_month_button"]
        prevButton.tap()

        // Wait for UI to update
        Thread.sleep(forTimeInterval: 0.5)

        let updatedLabel = app.staticTexts["expenses_month_label"]
        XCTAssertTrue(updatedLabel.waitForExistence(timeout: 3))
        XCTAssertNotEqual(updatedLabel.label, initialMonth, "Month label should change after tapping prev")

        let nextButton = app.buttons["expenses_next_month_button"]
        nextButton.tap()

        Thread.sleep(forTimeInterval: 0.5)

        let restoredLabel = app.staticTexts["expenses_month_label"]
        XCTAssertTrue(restoredLabel.waitForExistence(timeout: 3))
        XCTAssertEqual(restoredLabel.label, initialMonth, "Month should return to original after tapping next")
    }

    @MainActor
    func testTotalAmountDisplayed() throws {
        try launchAndLogin()

        let totalText = app.staticTexts["Total"]
        XCTAssertTrue(totalText.waitForExistence(timeout: 5), "Total amount label should exist")
    }

    @MainActor
    func testSwitchToMonthlyTab() throws {
        try launchAndLogin()

        let monthlyTab = app.buttons["expenses_monthly_tab"]
        XCTAssertTrue(monthlyTab.waitForExistence(timeout: 5))
        monthlyTab.tap()

        let monthlyView = app.scrollViews["expenses_monthly_view"]
        XCTAssertTrue(monthlyView.waitForExistence(timeout: 5), "Monthly view should appear")
    }

    @MainActor
    func testSwitchToCalendarTab() throws {
        try launchAndLogin()

        let calendarTab = app.buttons["expenses_calendar_tab"]
        XCTAssertTrue(calendarTab.waitForExistence(timeout: 5))
        calendarTab.tap()

        let calendarView = app.scrollViews["expenses_calendar_view"]
        XCTAssertTrue(calendarView.waitForExistence(timeout: 5), "Calendar view should appear")
    }

    @MainActor
    func testSwitchBackToDailyTab() throws {
        try launchAndLogin()

        let monthlyTab = app.buttons["expenses_monthly_tab"]
        XCTAssertTrue(monthlyTab.waitForExistence(timeout: 5))
        monthlyTab.tap()

        let dailyTab = app.buttons["expenses_daily_tab"]
        dailyTab.tap()

        let dailyView = app.scrollViews["expenses_daily_view"]
        XCTAssertTrue(dailyView.waitForExistence(timeout: 5), "Daily view should reappear")
    }

    @MainActor
    func testTapExpenseOpensEdit() throws {
        try launchAndLogin()

        let dailyView = app.scrollViews["expenses_daily_view"]
        XCTAssertTrue(dailyView.waitForExistence(timeout: 5))

        let firstExpenseButton = dailyView.buttons.firstMatch
        guard firstExpenseButton.waitForExistence(timeout: 5) else {
            throw XCTSkip("No expenses available to tap")
        }
        firstExpenseButton.tap()

        let saveButton = app.buttons["addexpense_save_button"]
        XCTAssertTrue(saveButton.waitForExistence(timeout: 5), "Add expense sheet should open in edit mode")
    }
}
