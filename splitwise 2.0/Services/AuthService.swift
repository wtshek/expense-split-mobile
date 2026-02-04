import Foundation
import Supabase

enum AuthProvider: String, Sendable {
    case google
    case apple
}

protocol AuthServiceProtocol: Sendable {
    func signInWithEmail(email: String, password: String) async throws
    func signUpWithEmail(email: String, password: String) async throws
    func signInWithProvider(_ provider: AuthProvider) async throws
    func signOut() async throws
    func getCurrentSession() async -> Bool
    func getCurrentUser() async -> CurrentUser?
    func resetPasswordForEmail(email: String) async throws
    func updatePassword(newPassword: String) async throws
}

struct SupabaseAuthService: AuthServiceProtocol {
    func signInWithEmail(email: String, password: String) async throws {
        try await supabase.auth.signIn(email: email, password: password)
    }

    func signUpWithEmail(email: String, password: String) async throws {
        try await supabase.auth.signUp(email: email, password: password)
    }

    func signInWithProvider(_ provider: AuthProvider) async throws {
        let supabaseProvider: Auth.Provider
        switch provider {
        case .google:
            supabaseProvider = .google
        case .apple:
            supabaseProvider = .apple
        }
        try await supabase.auth.signInWithOAuth(provider: supabaseProvider)
    }

    func signOut() async throws {
        try await supabase.auth.signOut()
    }

    func getCurrentSession() async -> Bool {
        do {
            _ = try await supabase.auth.session
            return true
        } catch {
            return false
        }
    }

    func getCurrentUser() async -> CurrentUser? {
        do {
            let session = try await supabase.auth.session
            return CurrentUser(id: session.user.id, email: session.user.email)
        } catch {
            return nil
        }
    }

    func resetPasswordForEmail(email: String) async throws {
        try await supabase.auth.resetPasswordForEmail(email)
    }

    func updatePassword(newPassword: String) async throws {
        try await supabase.auth.update(user: UserAttributes(password: newPassword))
    }
}

enum MockAuthServiceError: Error {
    case forced
}

final class MockAuthService: AuthServiceProtocol, @unchecked Sendable {
    var shouldThrow = false
    var hasSession = false
    var userToReturn: CurrentUser? = nil

    var signInWithEmailCallCount = 0
    var lastSignInEmail: String?
    var lastSignInPassword: String?

    var signUpWithEmailCallCount = 0
    var lastSignUpEmail: String?
    var lastSignUpPassword: String?

    var signInWithProviderCallCount = 0
    var lastProvider: AuthProvider?

    var signOutCallCount = 0

    var resetPasswordForEmailCallCount = 0
    var lastResetEmail: String?

    var updatePasswordCallCount = 0
    var lastUpdatedPassword: String?

    func signInWithEmail(email: String, password: String) async throws {
        if shouldThrow { throw MockAuthServiceError.forced }
        signInWithEmailCallCount += 1
        lastSignInEmail = email
        lastSignInPassword = password
    }

    func signUpWithEmail(email: String, password: String) async throws {
        if shouldThrow { throw MockAuthServiceError.forced }
        signUpWithEmailCallCount += 1
        lastSignUpEmail = email
        lastSignUpPassword = password
    }

    func signInWithProvider(_ provider: AuthProvider) async throws {
        if shouldThrow { throw MockAuthServiceError.forced }
        signInWithProviderCallCount += 1
        lastProvider = provider
    }

    func signOut() async throws {
        if shouldThrow { throw MockAuthServiceError.forced }
        signOutCallCount += 1
    }

    func getCurrentSession() async -> Bool {
        return hasSession
    }

    func getCurrentUser() async -> CurrentUser? {
        return userToReturn
    }

    func resetPasswordForEmail(email: String) async throws {
        if shouldThrow { throw MockAuthServiceError.forced }
        resetPasswordForEmailCallCount += 1
        lastResetEmail = email
    }

    func updatePassword(newPassword: String) async throws {
        if shouldThrow { throw MockAuthServiceError.forced }
        updatePasswordCallCount += 1
        lastUpdatedPassword = newPassword
    }
}
