import XCTest

final class SignUpE2ETests: E2ETestBase {

    @MainActor
    private func navigateToSignUp() {
        app.launch()

        let createAccountLink = app.buttons["login_create_account_link"]
        XCTAssertTrue(createAccountLink.waitForExistence(timeout: 5))
        createAccountLink.tap()

        let signUpTitle = app.staticTexts["Create account"]
        XCTAssertTrue(signUpTitle.waitForExistence(timeout: 5), "Should navigate to sign up screen")
    }

    @MainActor
    func testSignUpScreenShowsAllFields() throws {
        navigateToSignUp()

        let emailField = app.textFields["signup_email_field"]
        let passwordField = app.secureTextFields["signup_password_field"]
        let confirmPasswordField = app.secureTextFields["signup_confirm_password_field"]
        let continueButton = app.buttons["signup_continue_button"]

        XCTAssertTrue(emailField.exists, "Email field should be visible")
        XCTAssertTrue(passwordField.exists, "Password field should be visible")
        XCTAssertTrue(confirmPasswordField.exists, "Confirm password field should be visible")
        XCTAssertTrue(continueButton.exists, "Continue button should be visible")
    }

    @MainActor
    func testContinueDisabledWithEmptyForm() throws {
        navigateToSignUp()

        let continueButton = app.buttons["signup_continue_button"]
        XCTAssertFalse(continueButton.isEnabled, "Continue should be disabled with empty form")
    }

    @MainActor
    func testContinueDisabledPasswordMismatch() throws {
        navigateToSignUp()

        let emailField = app.textFields["signup_email_field"]
        emailField.tap()
        emailField.typeText("test@example.com")

        let passwordField = app.secureTextFields["signup_password_field"]
        passwordField.tap()
        passwordField.typeText("password123")

        // Dismiss password autofill suggestion
        app.staticTexts["Create account"].tap()

        let confirmPasswordField = app.secureTextFields["signup_confirm_password_field"]
        confirmPasswordField.tap()
        confirmPasswordField.typeText("different456")

        // Dismiss keyboard
        app.staticTexts["Create account"].tap()

        let continueButton = app.buttons["signup_continue_button"]
        XCTAssertFalse(continueButton.isEnabled, "Continue should be disabled with mismatched passwords")
    }

    @MainActor
    func testNavigateBackToSignIn() throws {
        navigateToSignUp()

        let signInLink = app.buttons["signup_signin_link"]
        XCTAssertTrue(signInLink.exists, "Sign in link should be visible")
        signInLink.tap()

        let loginTitle = app.staticTexts["Welcome back"]
        XCTAssertTrue(loginTitle.waitForExistence(timeout: 5), "Should navigate back to login screen")
    }
}
