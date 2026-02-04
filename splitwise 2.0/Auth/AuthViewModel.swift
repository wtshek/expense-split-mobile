import SwiftUI
import Combine

@MainActor
class AuthViewModel: ObservableObject {
    @Published var email: String = ""
    @Published var password: String = ""
    @Published var confirmPassword: String = ""
    @Published var isLoading: Bool = false
    @Published var errorMessage: String? = nil
    @Published var showError: Bool = false
    @Published var isAuthenticated: Bool = false
    @Published var currentUser: CurrentUser? = nil
    @Published var showForgotPassword: Bool = false
    @Published var showResetPassword: Bool = false
    @Published var resetEmailSent: Bool = false
    @Published var newPassword: String = ""
    @Published var confirmNewPassword: String = ""

    private let authService: AuthServiceProtocol

    init(authService: AuthServiceProtocol = SupabaseAuthService()) {
        self.authService = authService
    }

    var isValidEmail: Bool {
        let parts = email.split(separator: "@")
        return parts.count == 2 && !parts[0].isEmpty && parts[1].contains(".")
    }

    var isValidPassword: Bool {
        password.count >= 8
    }

    var passwordValidationError: String? {
        guard !password.isEmpty else { return nil }
        guard password.count < 8 else { return nil }
        return "Password must be at least 8 characters"
    }

    var passwordsMatch: Bool {
        password == confirmPassword
    }

    var isLoginFormValid: Bool {
        isValidEmail && isValidPassword
    }

    var isSignUpFormValid: Bool {
        isValidEmail && isValidPassword && passwordsMatch
    }

    var isResetPasswordFormValid: Bool {
        newPassword.count >= 8 && newPassword == confirmNewPassword
    }

    func signInWithEmail() async {
        isLoading = true
        defer { isLoading = false }

        do {
            try await authService.signInWithEmail(email: email, password: password)
            isAuthenticated = true
            await fetchCurrentUser()
        } catch {
            errorMessage = error.localizedDescription
            showError = true
        }
    }

    func signUpWithEmail() async {
        isLoading = true
        defer { isLoading = false }

        do {
            try await authService.signUpWithEmail(email: email, password: password)
            isAuthenticated = true
            await fetchCurrentUser()
        } catch {
            errorMessage = error.localizedDescription
            showError = true
        }
    }

    func signInWithProvider(_ provider: AuthProvider) async {
        isLoading = true
        defer { isLoading = false }

        do {
            try await authService.signInWithProvider(provider)
            isAuthenticated = true
            await fetchCurrentUser()
        } catch {
            errorMessage = error.localizedDescription
            showError = true
        }
    }

    func signOut() async {
        do {
            try await authService.signOut()
            isAuthenticated = false
            currentUser = nil
        } catch {
            errorMessage = error.localizedDescription
            showError = true
        }
    }

    func checkSession() async {
        isAuthenticated = await authService.getCurrentSession()
        if isAuthenticated {
            await fetchCurrentUser()
        }
    }

    private func fetchCurrentUser() async {
        currentUser = await authService.getCurrentUser()
    }

    func requestPasswordReset() async {
        isLoading = true
        defer { isLoading = false }

        do {
            try await authService.resetPasswordForEmail(email: email)
            resetEmailSent = true
        } catch {
            errorMessage = error.localizedDescription
            showError = true
        }
    }

    func updatePassword() async {
        isLoading = true
        defer { isLoading = false }

        do {
            try await authService.updatePassword(newPassword: newPassword)
            isAuthenticated = true
            showResetPassword = false
        } catch {
            errorMessage = error.localizedDescription
            showError = true
        }
    }

    func handlePasswordRecovery() {
        showForgotPassword = false
        showResetPassword = true
    }
}
