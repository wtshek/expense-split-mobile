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

    @Test func passwordValidationErrorReturnsMessageWhenPasswordTooShort() {
        let vm = makeViewModel()
        vm.password = "1234567"
        #expect(vm.passwordValidationError == "Password must be at least 8 characters")
    }

    @Test func passwordValidationErrorReturnsNilWhenPasswordValid() {
        let vm = makeViewModel()
        vm.password = "12345678"
        #expect(vm.passwordValidationError == nil)
    }

    @Test func passwordValidationErrorReturnsNilWhenPasswordEmpty() {
        let vm = makeViewModel()
        vm.password = ""
        #expect(vm.passwordValidationError == nil)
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

    // MARK: - Forgot/Reset password defaults

    @Test func defaultShowForgotPasswordIsFalse() {
        let vm = makeViewModel()
        #expect(vm.showForgotPassword == false)
    }

    @Test func defaultShowResetPasswordIsFalse() {
        let vm = makeViewModel()
        #expect(vm.showResetPassword == false)
    }

    @Test func defaultResetEmailSentIsFalse() {
        let vm = makeViewModel()
        #expect(vm.resetEmailSent == false)
    }

    @Test func defaultNewPasswordIsEmpty() {
        let vm = makeViewModel()
        #expect(vm.newPassword == "")
    }

    @Test func defaultConfirmNewPasswordIsEmpty() {
        let vm = makeViewModel()
        #expect(vm.confirmNewPassword == "")
    }

    // MARK: - Reset password validation

    @Test func isResetPasswordFormValidWhenPasswordsMatchAndLongEnough() {
        let vm = makeViewModel()
        vm.newPassword = "12345678"
        vm.confirmNewPassword = "12345678"
        #expect(vm.isResetPasswordFormValid == true)
    }

    @Test func isResetPasswordFormInvalidWhenPasswordTooShort() {
        let vm = makeViewModel()
        vm.newPassword = "1234567"
        vm.confirmNewPassword = "1234567"
        #expect(vm.isResetPasswordFormValid == false)
    }

    @Test func isResetPasswordFormInvalidWhenPasswordsDontMatch() {
        let vm = makeViewModel()
        vm.newPassword = "12345678"
        vm.confirmNewPassword = "different"
        #expect(vm.isResetPasswordFormValid == false)
    }

    // MARK: - Request password reset

    @Test func requestPasswordResetCallsServiceWithEmail() async {
        let mock = MockAuthService()
        let vm = makeViewModel(authService: mock)
        vm.email = "forgot@example.com"

        await vm.requestPasswordReset()

        #expect(mock.resetPasswordForEmailCallCount == 1)
        #expect(mock.lastResetEmail == "forgot@example.com")
    }

    @Test func requestPasswordResetSetsResetEmailSentOnSuccess() async {
        let mock = MockAuthService()
        let vm = makeViewModel(authService: mock)
        vm.email = "forgot@example.com"

        await vm.requestPasswordReset()

        #expect(vm.resetEmailSent == true)
    }

    @Test func requestPasswordResetSetsErrorOnFailure() async {
        let mock = MockAuthService()
        mock.shouldThrow = true
        let vm = makeViewModel(authService: mock)
        vm.email = "forgot@example.com"

        await vm.requestPasswordReset()

        #expect(vm.resetEmailSent == false)
        #expect(vm.showError == true)
        #expect(vm.errorMessage != nil)
    }

    @Test func requestPasswordResetSetsIsLoadingToFalseAfterCompletion() async {
        let mock = MockAuthService()
        let vm = makeViewModel(authService: mock)
        vm.email = "forgot@example.com"

        await vm.requestPasswordReset()

        #expect(vm.isLoading == false)
    }

    // MARK: - Update password

    @Test func updatePasswordCallsServiceWithNewPassword() async {
        let mock = MockAuthService()
        let vm = makeViewModel(authService: mock)
        vm.newPassword = "newpass123"

        await vm.updatePassword()

        #expect(mock.updatePasswordCallCount == 1)
        #expect(mock.lastUpdatedPassword == "newpass123")
    }

    @Test func updatePasswordSetsAuthenticatedOnSuccess() async {
        let mock = MockAuthService()
        let vm = makeViewModel(authService: mock)
        vm.newPassword = "newpass123"

        await vm.updatePassword()

        #expect(vm.isAuthenticated == true)
        #expect(vm.showResetPassword == false)
    }

    @Test func updatePasswordSetsErrorOnFailure() async {
        let mock = MockAuthService()
        mock.shouldThrow = true
        let vm = makeViewModel(authService: mock)
        vm.newPassword = "newpass123"

        await vm.updatePassword()

        #expect(vm.isAuthenticated == false)
        #expect(vm.showError == true)
        #expect(vm.errorMessage != nil)
    }

    @Test func updatePasswordSetsIsLoadingToFalseAfterCompletion() async {
        let mock = MockAuthService()
        mock.shouldThrow = true
        let vm = makeViewModel(authService: mock)
        vm.newPassword = "newpass123"

        await vm.updatePassword()

        #expect(vm.isLoading == false)
    }

    // MARK: - Handle password recovery

    @Test func handlePasswordRecoverySetsShowResetPasswordTrue() {
        let vm = makeViewModel()
        vm.handlePasswordRecovery()
        #expect(vm.showResetPassword == true)
    }

    @Test func defaultCurrentUserIsNil() {
        let vm = makeViewModel()
        #expect(vm.currentUser == nil)
    }

    @Test func signInSetsCurrentUserOnSuccess() async {
        let mock = MockAuthService()
        let expectedUser = CurrentUser(
            id: UUID(uuidString: "550e8400-e29b-41d4-a716-446655440000")!,
            email: "test@example.com"
        )
        mock.userToReturn = expectedUser
        let vm = makeViewModel(authService: mock)
        vm.email = "test@example.com"
        vm.password = "password123"

        await vm.signInWithEmail()

        #expect(vm.currentUser == expectedUser)
    }

    @Test func signUpSetsCurrentUserOnSuccess() async {
        let mock = MockAuthService()
        let expectedUser = CurrentUser(
            id: UUID(uuidString: "660e8400-e29b-41d4-a716-446655440001")!,
            email: "new@example.com"
        )
        mock.userToReturn = expectedUser
        let vm = makeViewModel(authService: mock)
        vm.email = "new@example.com"
        vm.password = "password123"
        vm.confirmPassword = "password123"

        await vm.signUpWithEmail()

        #expect(vm.currentUser == expectedUser)
    }

    @Test func signInWithProviderSetsCurrentUserOnSuccess() async {
        let mock = MockAuthService()
        let expectedUser = CurrentUser(
            id: UUID(uuidString: "770e8400-e29b-41d4-a716-446655440002")!,
            email: "provider@example.com"
        )
        mock.userToReturn = expectedUser
        let vm = makeViewModel(authService: mock)

        await vm.signInWithProvider(.google)

        #expect(vm.currentUser == expectedUser)
    }

    @Test func checkSessionSetsCurrentUserWhenSessionExists() async {
        let mock = MockAuthService()
        mock.hasSession = true
        let expectedUser = CurrentUser(
            id: UUID(uuidString: "880e8400-e29b-41d4-a716-446655440003")!,
            email: "session@example.com"
        )
        mock.userToReturn = expectedUser
        let vm = makeViewModel(authService: mock)

        await vm.checkSession()

        #expect(vm.currentUser == expectedUser)
    }

    @Test func checkSessionDoesNotSetCurrentUserWhenNoSession() async {
        let mock = MockAuthService()
        mock.hasSession = false
        mock.userToReturn = CurrentUser(
            id: UUID(),
            email: "shouldnot@appear.com"
        )
        let vm = makeViewModel(authService: mock)

        await vm.checkSession()

        #expect(vm.currentUser == nil)
    }

    @Test func signOutClearsCurrentUser() async {
        let mock = MockAuthService()
        let initialUser = CurrentUser(
            id: UUID(uuidString: "990e8400-e29b-41d4-a716-446655440004")!,
            email: "user@example.com"
        )
        mock.userToReturn = initialUser
        let vm = makeViewModel(authService: mock)
        vm.email = "user@example.com"
        vm.password = "password123"
        await vm.signInWithEmail()
        #expect(vm.currentUser != nil)

        await vm.signOut()

        #expect(vm.currentUser == nil)
    }
}
