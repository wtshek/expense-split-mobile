import XCTest

class E2ETestBase: XCTestCase {
    var app: XCUIApplication!

    var testEmail: String {
        ProcessInfo.processInfo.environment["E2E_TEST_EMAIL"] ?? ""
    }

    var testPassword: String {
        ProcessInfo.processInfo.environment["E2E_TEST_PASSWORD"] ?? ""
    }

    var hasCredentials: Bool {
        !testEmail.isEmpty && !testPassword.isEmpty
    }

    override func setUp() {
        super.setUp()
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchArguments = ["--ui-testing", "-UITextFieldPasswordAutofillDisabled", "YES"]
        app.launchEnvironment["SUPABASE_URL"] = ProcessInfo.processInfo.environment["SUPABASE_URL"] ?? ""
        app.launchEnvironment["SUPABASE_ANON_KEY"] = ProcessInfo.processInfo.environment["SUPABASE_ANON_KEY"] ?? ""

        addUIInterruptionMonitor(withDescription: "System Dialog") { alert -> Bool in
            let buttons = ["Not Now", "Don't Save", "Don't Allow", "Cancel"]
            for button in buttons {
                if alert.buttons[button].exists {
                    alert.buttons[button].tap()
                    return true
                }
            }
            return false
        }
    }

    override func tearDown() {
        app = nil
        super.tearDown()
    }

    @MainActor
    func launchAndLogin() throws {
        try XCTSkipIf(!hasCredentials, "Set E2E_TEST_EMAIL and E2E_TEST_PASSWORD to run this test")

        app.launch()

        let emailField = app.textFields["login_email_field"]
        XCTAssertTrue(emailField.waitForExistence(timeout: 5))
        emailField.tap()
        emailField.typeText(testEmail)

        // Password field renders as TextField in --ui-testing mode to avoid save password prompt
        let passwordField = app.textFields["login_password_field"]
        passwordField.tap()
        passwordField.typeText(testPassword)

        let continueButton = app.buttons["login_continue_button"]
        continueButton.tap()

        let mainTabView = app.otherElements["main_tab_view"]
        XCTAssertTrue(mainTabView.waitForExistence(timeout: 10), "Should navigate to main tab after login")
    }

    @MainActor
    func navigateToTab(_ tabId: String) {
        let tabButton = app.buttons["tab_\(tabId)_button"]
        tabButton.tap()
    }
}
