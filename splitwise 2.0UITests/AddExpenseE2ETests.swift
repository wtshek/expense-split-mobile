import XCTest

final class AddExpenseE2ETests: E2ETestBase {

    @MainActor
    private func openAddExpense() throws {
        try launchAndLogin()
        navigateToTab("addExpense")

        let saveButton = app.buttons["addexpense_save_button"]
        XCTAssertTrue(saveButton.waitForExistence(timeout: 5), "Add expense sheet should open")
    }

    @MainActor
    func testAddExpenseSheetOpens() throws {
        try openAddExpense()

        XCTAssertTrue(app.buttons["addexpense_group_row"].exists, "Group row should be visible")
        XCTAssertTrue(app.buttons["addexpense_save_button"].exists, "Save button should be visible")
    }

    @MainActor
    func testAddExpenseShowsRequiredElements() throws {
        try openAddExpense()

        XCTAssertTrue(app.buttons["addexpense_group_row"].exists, "Group row should exist")
        XCTAssertTrue(app.textFields["addexpense_amount_field_0"].exists, "Amount field should exist")
        XCTAssertTrue(app.textFields["addexpense_note_field_0"].exists, "Note field should exist")
        XCTAssertTrue(app.buttons["addexpense_add_more_button"].exists, "Add more button should exist")
    }

    @MainActor
    func testSaveDisabledWithEmptyForm() throws {
        try openAddExpense()

        let saveButton = app.buttons["addexpense_save_button"]
        XCTAssertFalse(saveButton.isEnabled, "Save should be disabled with empty form")
    }

    @MainActor
    func testSelectCategory() throws {
        try openAddExpense()

        let categoryRow = app.buttons["addexpense_category_row_0"]
        XCTAssertTrue(categoryRow.waitForExistence(timeout: 5), "Category row should exist")
        categoryRow.tap()

        let categoryNav = app.navigationBars["Category"]
        XCTAssertTrue(categoryNav.waitForExistence(timeout: 5), "Category picker should appear")

        app.navigationBars["Category"].buttons.firstMatch.tap()

        let saveButton = app.buttons["addexpense_save_button"]
        XCTAssertTrue(saveButton.waitForExistence(timeout: 5), "Should return to add expense")
    }

    @MainActor
    func testEnterAmount() throws {
        try openAddExpense()

        let amountField = app.textFields["addexpense_amount_field_0"]
        amountField.tap()
        amountField.typeText("25.50")

        XCTAssertEqual(amountField.value as? String, "25.50", "Amount should be entered")
    }

    @MainActor
    func testDismissAddExpense() throws {
        try openAddExpense()

        let backButton = app.buttons["addexpense_back_button"]
        XCTAssertTrue(backButton.exists, "Back button should exist")
        backButton.tap()

        let dailyView = app.scrollViews["expenses_daily_view"]
        XCTAssertTrue(dailyView.waitForExistence(timeout: 5), "Should return to expense list")
    }

    @MainActor
    func testAddMultipleExpenseItems() throws {
        try openAddExpense()

        let addMoreButton = app.buttons["addexpense_add_more_button"]
        addMoreButton.tap()

        let secondAmountField = app.textFields["addexpense_amount_field_1"]
        XCTAssertTrue(secondAmountField.waitForExistence(timeout: 3), "Second amount field should appear")
    }

    @MainActor
    func testCreatePersonalExpense() throws {
        try openAddExpense()

        // Select a category via navigation
        let categoryRow = app.buttons["addexpense_category_row_0"]
        categoryRow.tap()

        let categoryNav = app.navigationBars["Category"]
        XCTAssertTrue(categoryNav.waitForExistence(timeout: 5), "Category picker should appear")

        // Tap the first category in the list
        let categoryPicker = app.scrollViews["addexpense_category_picker"]
        let firstCategoryButton = categoryPicker.buttons.firstMatch
        XCTAssertTrue(firstCategoryButton.waitForExistence(timeout: 3))
        firstCategoryButton.tap()

        // Should auto-navigate back after selection
        let amountField = app.textFields["addexpense_amount_field_0"]
        XCTAssertTrue(amountField.waitForExistence(timeout: 5))
        amountField.tap()
        amountField.typeText("15.00")

        let noteField = app.textFields["addexpense_note_field_0"]
        noteField.tap()
        noteField.typeText("Test expense")

        let saveButton = app.buttons["addexpense_save_button"]
        saveButton.tap()

        let dailyView = app.scrollViews["expenses_daily_view"]
        XCTAssertTrue(dailyView.waitForExistence(timeout: 10), "Should return to expense list after saving")
    }
}
