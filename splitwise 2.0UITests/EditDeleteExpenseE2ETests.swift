import XCTest

final class EditDeleteExpenseE2ETests: E2ETestBase {

    @MainActor
    private func createExpenseThenOpenForEdit() throws {
        try launchAndLogin()

        // Create an expense first
        navigateToTab("addExpense")
        let saveButton = app.buttons["addexpense_save_button"]
        XCTAssertTrue(saveButton.waitForExistence(timeout: 5))

        // Select a category via navigation
        let categoryRow = app.buttons["addexpense_category_row_0"]
        categoryRow.tap()

        let categoryNav = app.navigationBars["Category"]
        XCTAssertTrue(categoryNav.waitForExistence(timeout: 5))

        // Tap the first category
        let categoryPicker = app.scrollViews["addexpense_category_picker"]
        let firstCategoryButton = categoryPicker.buttons.firstMatch
        XCTAssertTrue(firstCategoryButton.waitForExistence(timeout: 3))
        firstCategoryButton.tap()

        // Should auto-navigate back after selection
        let amountField = app.textFields["addexpense_amount_field_0"]
        XCTAssertTrue(amountField.waitForExistence(timeout: 5))
        amountField.tap()
        amountField.typeText("99.99")

        // Save the expense
        let save = app.buttons["addexpense_save_button"]
        save.tap()

        // Wait for return to expense list
        let dailyView = app.scrollViews["expenses_daily_view"]
        XCTAssertTrue(dailyView.waitForExistence(timeout: 10))

        // Now tap the first expense to open edit
        let firstExpenseButton = dailyView.buttons.firstMatch
        XCTAssertTrue(firstExpenseButton.waitForExistence(timeout: 5))
        firstExpenseButton.tap()

        let editSaveButton = app.buttons["addexpense_save_button"]
        XCTAssertTrue(editSaveButton.waitForExistence(timeout: 5), "Edit sheet should open")
    }

    @MainActor
    func testTapExpenseOpensEditView() throws {
        try createExpenseThenOpenForEdit()

        let amountField = app.textFields["addexpense_amount_field_0"]
        XCTAssertTrue(amountField.exists, "Amount field should exist in edit mode")
    }

    @MainActor
    func testEditViewShowsSaveChanges() throws {
        try createExpenseThenOpenForEdit()

        let saveButton = app.buttons["addexpense_save_button"]
        XCTAssertTrue(saveButton.waitForExistence(timeout: 5))
        XCTAssertEqual(saveButton.label, "Save Changes", "Save button should show 'Save Changes' in edit mode")
    }

    @MainActor
    func testEditViewShowsDeleteButton() throws {
        try createExpenseThenOpenForEdit()

        let deleteButton = app.buttons["addexpense_delete_button"]
        XCTAssertTrue(deleteButton.exists, "Delete button should exist in edit mode")
    }

    @MainActor
    func testDeleteShowsConfirmation() throws {
        try createExpenseThenOpenForEdit()

        let deleteButton = app.buttons["addexpense_delete_button"]
        deleteButton.tap()

        let deleteAlert = app.alerts["Delete Expense"]
        XCTAssertTrue(deleteAlert.waitForExistence(timeout: 5), "Delete confirmation alert should appear")

        // Dismiss the alert
        deleteAlert.buttons["Cancel"].tap()
    }
}
