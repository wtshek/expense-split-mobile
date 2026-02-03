import Testing
import Foundation
@testable import splitwise_2_0

struct AuthServiceTests {

    @Test func mockServiceDefaultsToNotThrowing() {
        let mock = MockAuthService()
        #expect(mock.shouldThrow == false)
    }

    @Test func signInWithEmailCallsCorrectly() async throws {
        let mock = MockAuthService()
        try await mock.signInWithEmail(email: "test@example.com", password: "password123")
        #expect(mock.signInWithEmailCallCount == 1)
    }

    @Test func signInWithEmailTracksCredentials() async throws {
        let mock = MockAuthService()
        try await mock.signInWithEmail(email: "user@test.com", password: "secret")
        #expect(mock.lastSignInEmail == "user@test.com")
        #expect(mock.lastSignInPassword == "secret")
    }

    @Test func signInWithEmailThrowsWhenConfigured() async {
        let mock = MockAuthService()
        mock.shouldThrow = true

        do {
            try await mock.signInWithEmail(email: "test@example.com", password: "pass")
            #expect(Bool(false), "Expected error to be thrown")
        } catch {
            #expect(error is MockAuthServiceError)
        }
    }

    @Test func signUpWithEmailCallsCorrectly() async throws {
        let mock = MockAuthService()
        try await mock.signUpWithEmail(email: "new@example.com", password: "password123")
        #expect(mock.signUpWithEmailCallCount == 1)
    }

    @Test func signUpWithEmailTracksCredentials() async throws {
        let mock = MockAuthService()
        try await mock.signUpWithEmail(email: "new@test.com", password: "newpass")
        #expect(mock.lastSignUpEmail == "new@test.com")
        #expect(mock.lastSignUpPassword == "newpass")
    }

    @Test func signUpWithEmailThrowsWhenConfigured() async {
        let mock = MockAuthService()
        mock.shouldThrow = true

        do {
            try await mock.signUpWithEmail(email: "new@example.com", password: "pass")
            #expect(Bool(false), "Expected error to be thrown")
        } catch {
            #expect(error is MockAuthServiceError)
        }
    }

    @Test func signInWithProviderTracksProvider() async throws {
        let mock = MockAuthService()
        try await mock.signInWithProvider(.google)
        #expect(mock.lastProvider == .google)
        #expect(mock.signInWithProviderCallCount == 1)
    }

    @Test func signOutIncrementsCallCount() async throws {
        let mock = MockAuthService()
        try await mock.signOut()
        #expect(mock.signOutCallCount == 1)
    }

    @Test func signOutThrowsWhenConfigured() async {
        let mock = MockAuthService()
        mock.shouldThrow = true

        do {
            try await mock.signOut()
            #expect(Bool(false), "Expected error to be thrown")
        } catch {
            #expect(error is MockAuthServiceError)
        }
    }

    @Test func getCurrentSessionReturnsConfiguredSession() async {
        let mock = MockAuthService()
        mock.hasSession = true
        let result = await mock.getCurrentSession()
        #expect(result == true)
    }

    @Test func getCurrentSessionReturnsNilByDefault() async {
        let mock = MockAuthService()
        let result = await mock.getCurrentSession()
        #expect(result == false)
    }

    @Test func resetPasswordForEmailCallsCorrectly() async throws {
        let mock = MockAuthService()
        try await mock.resetPasswordForEmail(email: "test@example.com")
        #expect(mock.resetPasswordForEmailCallCount == 1)
    }

    @Test func resetPasswordForEmailTracksEmail() async throws {
        let mock = MockAuthService()
        try await mock.resetPasswordForEmail(email: "forgot@test.com")
        #expect(mock.lastResetEmail == "forgot@test.com")
    }

    @Test func resetPasswordForEmailThrowsWhenConfigured() async {
        let mock = MockAuthService()
        mock.shouldThrow = true

        do {
            try await mock.resetPasswordForEmail(email: "test@example.com")
            #expect(Bool(false), "Expected error to be thrown")
        } catch {
            #expect(error is MockAuthServiceError)
        }
    }

    @Test func updatePasswordCallsCorrectly() async throws {
        let mock = MockAuthService()
        try await mock.updatePassword(newPassword: "newpass123")
        #expect(mock.updatePasswordCallCount == 1)
    }

    @Test func updatePasswordTracksPassword() async throws {
        let mock = MockAuthService()
        try await mock.updatePassword(newPassword: "securepass")
        #expect(mock.lastUpdatedPassword == "securepass")
    }

    @Test func updatePasswordThrowsWhenConfigured() async {
        let mock = MockAuthService()
        mock.shouldThrow = true

        do {
            try await mock.updatePassword(newPassword: "newpass")
            #expect(Bool(false), "Expected error to be thrown")
        } catch {
            #expect(error is MockAuthServiceError)
        }
    }
}
