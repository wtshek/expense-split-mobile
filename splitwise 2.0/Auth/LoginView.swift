import SwiftUI

struct LoginView: View {
    @ObservedObject var viewModel: AuthViewModel
    @Binding var showSignUp: Bool

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: SpacingTokens.lg) {
                Spacer()
                    .frame(height: SpacingTokens.xxxxl)

                Text("Welcome back")
                    .font(TypographyTokens.displayLarge.font)
                    .tracking(TypographyTokens.displayLarge.tracking)
                    .foregroundColor(ColorTokens.textPrimary)

                Text("Sign in to continue")
                    .font(TypographyTokens.bodyLarge.font)
                    .tracking(TypographyTokens.bodyLarge.tracking)
                    .foregroundColor(ColorTokens.textSecondary)

                Spacer()
                    .frame(height: SpacingTokens.md)

                BMTextField("Email address", text: $viewModel.email)
                    .keyboardType(.emailAddress)
                    .textContentType(.emailAddress)
                    .autocapitalization(.none)
                    .accessibilityIdentifier("login_email_field")

                BMSecureTextField("Password", text: $viewModel.password, accessibilityId: "login_password_field")

                HStack {
                    Spacer()
                    Button {
                        viewModel.showForgotPassword = true
                    } label: {
                        Text("Forgot password?")
                            .font(TypographyTokens.bodyMedium.font)
                            .tracking(TypographyTokens.bodyMedium.tracking)
                            .foregroundColor(ColorTokens.primaryMain)
                    }
                    .accessibilityIdentifier("login_forgot_password_button")
                }

                Spacer()
                    .frame(height: SpacingTokens.sm)

                BMButton("Continue", style: .primary) {
                    Task {
                        await viewModel.signInWithEmail()
                    }
                }
                .disabled(!viewModel.isLoginFormValid || viewModel.isLoading)
                .opacity(!viewModel.isLoginFormValid || viewModel.isLoading ? 0.6 : 1)
                .accessibilityIdentifier("login_continue_button")

                Spacer()
                    .frame(height: SpacingTokens.md)

                BMDivider(text: "Or sign in with")

                Spacer()
                    .frame(height: SpacingTokens.md)

                HStack(spacing: SpacingTokens.md) {
                    Button {
                        Task { await viewModel.signInWithProvider(.google) }
                    } label: {
                        HStack(spacing: SpacingTokens.sm) {
                            Image("google-logo")
                                .resizable()
                                .frame(width: IconTokens.sm, height: IconTokens.sm)
                            Text("Google")
                                .font(TypographyTokens.labelLarge.font)
                                .tracking(TypographyTokens.labelLarge.tracking)
                        }
                        .foregroundColor(ColorTokens.textPrimary)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, SpacingTokens.lg)
                        .background(ColorTokens.backgroundSecondary)
                        .cornerRadius(BorderRadiusTokens.xl)
                    }

                    Button {} label: {
                        HStack(spacing: SpacingTokens.sm) {
                            Image(systemName: "apple.logo")
                                .font(.system(size: IconTokens.sm))
                            Text("Apple")
                                .font(TypographyTokens.labelLarge.font)
                                .tracking(TypographyTokens.labelLarge.tracking)
                        }
                        .foregroundColor(ColorTokens.textPrimary)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, SpacingTokens.lg)
                        .background(ColorTokens.backgroundSecondary)
                        .cornerRadius(BorderRadiusTokens.xl)
                    }
                    .disabled(true)
                    .opacity(0.5)
                }

                Spacer()

                Button {
                    showSignUp = true
                } label: {
                    HStack(spacing: 0) {
                        Spacer()
                        Text("Don't have an account? ")
                            .font(TypographyTokens.bodyMedium.font)
                            .tracking(TypographyTokens.bodyMedium.tracking)
                            .foregroundColor(ColorTokens.textSecondary)
                        Text("Create an account")
                            .font(TypographyTokens.bodyMedium.font)
                            .tracking(TypographyTokens.bodyMedium.tracking)
                            .foregroundColor(ColorTokens.primaryMain)
                        Spacer()
                    }
                }
                .accessibilityIdentifier("login_create_account_link")
            }
            .padding(.horizontal, SpacingTokens.xxl)
        }
        .background(ColorTokens.backgroundPrimary)
        .alert("Error", isPresented: $viewModel.showError) {
            Button("OK", role: .cancel) {}
        } message: {
            if let message = viewModel.errorMessage {
                Text(message)
            }
        }
    }
}

#Preview {
    @Previewable @State var showSignUp = true
    LoginView(
        viewModel: AuthViewModel(authService: MockAuthService()),
        showSignUp: $showSignUp
    )
}
