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

    var passwordsMatch: Bool {
        password == confirmPassword
    }

    var isLoginFormValid: Bool {
        isValidEmail && isValidPassword
    }

    var isSignUpFormValid: Bool {
        isValidEmail && isValidPassword && passwordsMatch
    }

    func signInWithEmail() async {
        isLoading = true
        defer { isLoading = false }

        do {
            try await authService.signInWithEmail(email: email, password: password)
            isAuthenticated = true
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
        } catch {
            errorMessage = error.localizedDescription
            showError = true
        }
    }

    func signOut() async {
        do {
            try await authService.signOut()
            isAuthenticated = false
        } catch {
            errorMessage = error.localizedDescription
            showError = true
        }
    }

    func checkSession() async {
        isAuthenticated = await authService.getCurrentSession()
    }
}
