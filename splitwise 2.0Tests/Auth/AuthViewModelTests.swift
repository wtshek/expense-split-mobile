import Testing
import Foundation
import SwiftUI
@testable import splitwise_2_0

@MainActor
struct AuthViewModelTests {

    private func makeViewModel(
        authService: AuthServiceProtocol = MockAuthService()
    ) -> AuthViewModel {
        AuthViewModel(authService: authService)
    }

    // MARK: - Defaults

    @Test func defaultEmailIsEmpty() {
        let vm = makeViewModel()
        #expect(vm.email == "")
    }

    @Test func defaultPasswordIsEmpty() {
        let vm = makeViewModel()
        #expect(vm.password == "")
    }

    @Test func defaultConfirmPasswordIsEmpty() {
        let vm = makeViewModel()
        #expect(vm.confirmPassword == "")
    }

    @Test func defaultIsLoadingIsFalse() {
        let vm = makeViewModel()
        #expect(vm.isLoading == false)
    }

    @Test func defaultErrorMessageIsNil() {
        let vm = makeViewModel()
        #expect(vm.errorMessage == nil)
    }

    @Test func defaultIsAuthenticatedIsFalse() {
        let vm = makeViewModel()
        #expect(vm.isAuthenticated == false)
    }

    // MARK: - Validation

    @Test func isValidEmailReturnsTrueForValidEmail() {
        let vm = makeViewModel()
        vm.email = "user@example.com"
        #expect(vm.isValidEmail == true)
    }

    @Test func isValidEmailReturnsFalseForMissingAt() {
        let vm = makeViewModel()
        vm.email = "userexample.com"
        #expect(vm.isValidEmail == false)
    }

    @Test func isValidEmailReturnsFalseForEmpty() {
        let vm = makeViewModel()
        vm.email = ""
        #expect(vm.isValidEmail == false)
    }

    @Test func isValidPasswordReturnsTrueFor8Chars() {
        let vm = makeViewModel()
        vm.password = "12345678"
        #expect(vm.isValidPassword == true)
    }

    @Test func isValidPasswordReturnsFalseFor7Chars() {
        let vm = makeViewModel()
        vm.password = "1234567"
        #expect(vm.isValidPassword == false)
    }

    @Test func isLoginFormValidWhenBothFieldsValid() {
        let vm = makeViewModel()
        vm.email = "user@example.com"
        vm.password = "12345678"
        #expect(vm.isLoginFormValid == true)
    }

    @Test func isLoginFormInvalidWhenEmailBad() {
        let vm = makeViewModel()
        vm.email = "invalid"
        vm.password = "12345678"
        #expect(vm.isLoginFormValid == false)
    }

    @Test func isSignUpFormValidWhenAllFieldsValid() {
        let vm = makeViewModel()
        vm.email = "user@example.com"
        vm.password = "12345678"
        vm.confirmPassword = "12345678"
        #expect(vm.isSignUpFormValid == true)
    }

    @Test func isSignUpFormInvalidWhenPasswordsDontMatch() {
        let vm = makeViewModel()
        vm.email = "user@example.com"
        vm.password = "12345678"
        vm.confirmPassword = "different"
        #expect(vm.isSignUpFormValid == false)
    }

    // MARK: - Sign in

    @Test func signInCallsServiceWithCredentials() async {
        let mock = MockAuthService()
        let vm = makeViewModel(authService: mock)
        vm.email = "test@example.com"
        vm.password = "password123"

        await vm.signInWithEmail()

        #expect(mock.signInWithEmailCallCount == 1)
        #expect(mock.lastSignInEmail == "test@example.com")
        #expect(mock.lastSignInPassword == "password123")
    }

    @Test func signInSetsIsAuthenticatedOnSuccess() async {
        let mock = MockAuthService()
        let vm = makeViewModel(authService: mock)
        vm.email = "test@example.com"
        vm.password = "password123"

        await vm.signInWithEmail()

        #expect(vm.isAuthenticated == true)
    }

    @Test func signInSetsErrorOnFailure() async {
        let mock = MockAuthService()
        mock.shouldThrow = true
        let vm = makeViewModel(authService: mock)
        vm.email = "test@example.com"
        vm.password = "password123"

        await vm.signInWithEmail()

        #expect(vm.isAuthenticated == false)
        #expect(vm.showError == true)
        #expect(vm.errorMessage != nil)
    }

    @Test func signInSetsIsLoadingToFalseAfterCompletion() async {
        let mock = MockAuthService()
        let vm = makeViewModel(authService: mock)
        vm.email = "test@example.com"
        vm.password = "password123"

        await vm.signInWithEmail()

        #expect(vm.isLoading == false)
    }

    // MARK: - Sign up

    @Test func signUpCallsServiceWithCredentials() async {
        let mock = MockAuthService()
        let vm = makeViewModel(authService: mock)
        vm.email = "new@example.com"
        vm.password = "password123"
        vm.confirmPassword = "password123"

        await vm.signUpWithEmail()

        #expect(mock.signUpWithEmailCallCount == 1)
        #expect(mock.lastSignUpEmail == "new@example.com")
        #expect(mock.lastSignUpPassword == "password123")
    }

    @Test func signUpSetsIsAuthenticatedOnSuccess() async {
        let mock = MockAuthService()
        let vm = makeViewModel(authService: mock)
        vm.email = "new@example.com"
        vm.password = "password123"
        vm.confirmPassword = "password123"

        await vm.signUpWithEmail()

        #expect(vm.isAuthenticated == true)
    }

    @Test func signUpSetsErrorOnFailure() async {
        let mock = MockAuthService()
        mock.shouldThrow = true
        let vm = makeViewModel(authService: mock)
        vm.email = "new@example.com"
        vm.password = "password123"
        vm.confirmPassword = "password123"

        await vm.signUpWithEmail()

        #expect(vm.isAuthenticated == false)
        #expect(vm.showError == true)
        #expect(vm.errorMessage != nil)
    }

    // MARK: - Provider

    @Test func signInWithGoogleCallsServiceWithGoogle() async {
        let mock = MockAuthService()
        let vm = makeViewModel(authService: mock)

        await vm.signInWithProvider(.google)

        #expect(mock.signInWithProviderCallCount == 1)
        #expect(mock.lastProvider == .google)
    }

    @Test func signInWithGoogleSetsAuthenticatedOnSuccess() async {
        let mock = MockAuthService()
        let vm = makeViewModel(authService: mock)

        await vm.signInWithProvider(.google)

        #expect(vm.isAuthenticated == true)
    }

    // MARK: - Session

    @Test func checkSessionSetsAuthenticatedWhenSessionExists() async {
        let mock = MockAuthService()
        mock.hasSession = true
        let vm = makeViewModel(authService: mock)

        await vm.checkSession()

        #expect(vm.isAuthenticated == true)
    }

    @Test func checkSessionStaysNotAuthenticatedWhenNoSession() async {
        let mock = MockAuthService()
        mock.hasSession = false
        let vm = makeViewModel(authService: mock)

        await vm.checkSession()

        #expect(vm.isAuthenticated == false)
    }

    // MARK: - Sign out

    @Test func signOutClearsAuthState() async {
        let mock = MockAuthService()
        let vm = makeViewModel(authService: mock)
        vm.email = "test@example.com"
        vm.password = "password123"
        await vm.signInWithEmail()
        #expect(vm.isAuthenticated == true)

        await vm.signOut()

        #expect(vm.isAuthenticated == false)
    }
}
