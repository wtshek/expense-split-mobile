import XCTest

final class LoginE2ETests: XCTestCase {
    var app: XCUIApplication!

    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchArguments = ["--ui-testing"]
        app.launchEnvironment["SUPABASE_URL"] = ProcessInfo.processInfo.environment["SUPABASE_URL"] ?? ""
        app.launchEnvironment["SUPABASE_ANON_KEY"] = ProcessInfo.processInfo.environment["SUPABASE_ANON_KEY"] ?? ""
    }

    override func tearDownWithError() throws {
        app = nil
    }

    @MainActor
    func testLoginScreenIsDisplayedOnLaunch() throws {
        app.launch()

        let emailField = app.textFields["login_email_field"]
        let passwordField = app.secureTextFields["Password"]
        let continueButton = app.buttons["login_continue_button"]

        XCTAssertTrue(emailField.waitForExistence(timeout: 5), "Email field should be visible")
        XCTAssertTrue(passwordField.exists, "Password field should be visible")
        XCTAssertTrue(continueButton.exists, "Continue button should be visible")
    }

    @MainActor
    func testContinueButtonDisabledWithEmptyForm() throws {
        app.launch()

        let continueButton = app.buttons["login_continue_button"]
        XCTAssertTrue(continueButton.waitForExistence(timeout: 5))
        XCTAssertFalse(continueButton.isEnabled, "Continue should be disabled with empty fields")
    }

    @MainActor
    func testContinueButtonDisabledWithInvalidEmail() throws {
        app.launch()

        let emailField = app.textFields["login_email_field"]
        XCTAssertTrue(emailField.waitForExistence(timeout: 5))
        emailField.tap()
        emailField.typeText("notanemail")

        let passwordField = app.secureTextFields["Password"]
        passwordField.tap()
        passwordField.typeText("password123")

        let continueButton = app.buttons["login_continue_button"]
        XCTAssertFalse(continueButton.isEnabled, "Continue should be disabled with invalid email")
    }

    @MainActor
    func testContinueButtonDisabledWithShortPassword() throws {
        app.launch()

        let emailField = app.textFields["login_email_field"]
        XCTAssertTrue(emailField.waitForExistence(timeout: 5))
        emailField.tap()
        emailField.typeText("test@example.com")

        let passwordField = app.secureTextFields["Password"]
        passwordField.tap()
        passwordField.typeText("short")

        let continueButton = app.buttons["login_continue_button"]
        XCTAssertFalse(continueButton.isEnabled, "Continue should be disabled with short password")
    }

    @MainActor
    func testContinueButtonEnabledWithValidForm() throws {
        app.launch()

        let emailField = app.textFields["login_email_field"]
        XCTAssertTrue(emailField.waitForExistence(timeout: 5))
        emailField.tap()
        emailField.typeText("test@example.com")

        let passwordField = app.secureTextFields["Password"]
        passwordField.tap()
        passwordField.typeText("password123")

        let continueButton = app.buttons["login_continue_button"]
        XCTAssertTrue(continueButton.isEnabled, "Continue should be enabled with valid form")
    }

    @MainActor
    func testSuccessfulLoginNavigatesToMainTab() throws {
        let email = ProcessInfo.processInfo.environment["E2E_TEST_EMAIL"] ?? ""
        let password = ProcessInfo.processInfo.environment["E2E_TEST_PASSWORD"] ?? ""
        try XCTSkipIf(
            email.isEmpty || password.isEmpty,
            "Set E2E_TEST_EMAIL and E2E_TEST_PASSWORD environment variables in the scheme to run this test"
        )

        app.launch()

        let emailField = app.textFields["login_email_field"]
        XCTAssertTrue(emailField.waitForExistence(timeout: 5))
        emailField.tap()
        emailField.typeText(email)

        let passwordField = app.secureTextFields["Password"]
        passwordField.tap()
        passwordField.typeText(password)

        let continueButton = app.buttons["login_continue_button"]
        XCTAssertTrue(continueButton.isEnabled)
        continueButton.tap()

        let mainTabView = app.otherElements["main_tab_view"]
        XCTAssertTrue(mainTabView.waitForExistence(timeout: 10), "Should navigate to main tab after successful login")
    }

    @MainActor
    func testInvalidCredentialsShowsError() throws {
        app.launch()

        let emailField = app.textFields["login_email_field"]
        XCTAssertTrue(emailField.waitForExistence(timeout: 5))
        emailField.tap()
        emailField.typeText("wrong@example.com")

        let passwordField = app.secureTextFields["Password"]
        passwordField.tap()
        passwordField.typeText("wrongpassword123")

        let continueButton = app.buttons["login_continue_button"]
        continueButton.tap()

        let errorAlert = app.alerts["Error"]
        XCTAssertTrue(errorAlert.waitForExistence(timeout: 10), "Error alert should appear for invalid credentials")
        errorAlert.buttons["OK"].tap()
    }

    @MainActor
    func testForgotPasswordNavigation() throws {
        app.launch()

        let forgotButton = app.buttons["login_forgot_password_button"]
        XCTAssertTrue(forgotButton.waitForExistence(timeout: 5))
        forgotButton.tap()

        let forgotPasswordTitle = app.staticTexts["Forgot password"]
        XCTAssertTrue(forgotPasswordTitle.waitForExistence(timeout: 5), "Should navigate to forgot password screen")
    }

    @MainActor
    func testCreateAccountNavigation() throws {
        app.launch()

        let createAccountText = app.staticTexts["Create an account"]
        XCTAssertTrue(createAccountText.waitForExistence(timeout: 5))
        createAccountText.tap()

        let signUpTitle = app.staticTexts["Create account"]
        XCTAssertTrue(signUpTitle.waitForExistence(timeout: 5), "Should navigate to sign up screen")
    }
}
