import XCTest

final class ForgotPasswordE2ETests: E2ETestBase {

    @MainActor
    private func navigateToForgotPassword() {
        app.launch()

        let forgotButton = app.buttons["login_forgot_password_button"]
        XCTAssertTrue(forgotButton.waitForExistence(timeout: 5))
        forgotButton.tap()

        let forgotTitle = app.staticTexts["Forgot password"]
        XCTAssertTrue(forgotTitle.waitForExistence(timeout: 5), "Should navigate to forgot password screen")
    }

    @MainActor
    func testForgotPasswordScreenShowsElements() throws {
        navigateToForgotPassword()

        let emailField = app.textFields["forgotpassword_email_field"]
        let sendButton = app.buttons["forgotpassword_send_button"]

        XCTAssertTrue(emailField.exists, "Email field should be visible")
        XCTAssertTrue(sendButton.exists, "Send reset link button should be visible")
    }

    @MainActor
    func testSendDisabledWithEmptyEmail() throws {
        navigateToForgotPassword()

        let sendButton = app.buttons["forgotpassword_send_button"]
        XCTAssertFalse(sendButton.isEnabled, "Send should be disabled with empty email")
    }

    @MainActor
    func testSendDisabledWithInvalidEmail() throws {
        navigateToForgotPassword()

        let emailField = app.textFields["forgotpassword_email_field"]
        emailField.tap()
        emailField.typeText("notanemail")

        let sendButton = app.buttons["forgotpassword_send_button"]
        XCTAssertFalse(sendButton.isEnabled, "Send should be disabled with invalid email")
    }
}
