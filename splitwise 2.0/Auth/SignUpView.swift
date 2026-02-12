import SwiftUI

struct SignUpView: View {
    @ObservedObject var viewModel: AuthViewModel
    @Binding var showSignUp: Bool
    @State private var passwordFieldTouched: Bool = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: SpacingTokens.lg) {
                Spacer()
                    .frame(height: SpacingTokens.xxxxl)

                Text("Create account")
                    .font(TypographyTokens.displayLarge.font)
                    .tracking(TypographyTokens.displayLarge.tracking)
                    .foregroundColor(ColorTokens.textPrimary)

                Text("Sign up to get started")
                    .font(TypographyTokens.bodyLarge.font)
                    .tracking(TypographyTokens.bodyLarge.tracking)
                    .foregroundColor(ColorTokens.textSecondary)

                Spacer()
                    .frame(height: SpacingTokens.md)

                BMTextField("Email address", text: $viewModel.email)
                    .keyboardType(.emailAddress)
                    .textContentType(.emailAddress)
                    .autocapitalization(.none)
                    .accessibilityIdentifier("signup_email_field")

                BMSecureTextField(
                    "Password",
                    text: $viewModel.password,
                    errorMessage: passwordFieldTouched ? viewModel.passwordValidationError : nil,
                    onFocusChange: { focused in
                        if !focused {
                            passwordFieldTouched = true
                        }
                    },
                    accessibilityId: "signup_password_field"
                )

                BMSecureTextField("Confirm password", text: $viewModel.confirmPassword, accessibilityId: "signup_confirm_password_field")

                Spacer()
                    .frame(height: SpacingTokens.sm)

                BMButton("Continue", style: .primary) {
                    Task {
                        await viewModel.signUpWithEmail()
                    }
                }
                .disabled(!viewModel.isSignUpFormValid || viewModel.isLoading)
                .opacity(!viewModel.isSignUpFormValid || viewModel.isLoading ? 0.6 : 1)
                .accessibilityIdentifier("signup_continue_button")

                Spacer()
                    .frame(height: SpacingTokens.md)

                BMDivider(text: "Or sign up with")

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

                Text("By creating an account, you agree to our Terms of Service and Privacy Policy.")
                    .font(TypographyTokens.caption.font)
                    .tracking(TypographyTokens.caption.tracking)
                    .foregroundColor(ColorTokens.textTertiary)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)

                Spacer()

                Button {
                    showSignUp = false
                } label: {
                    HStack(spacing: 0) {
                        Spacer()
                        Text("Already have an account? ")
                            .font(TypographyTokens.bodyMedium.font)
                            .tracking(TypographyTokens.bodyMedium.tracking)
                            .foregroundColor(ColorTokens.textSecondary)
                        Text("Sign in")
                            .font(TypographyTokens.bodyMedium.font)
                            .tracking(TypographyTokens.bodyMedium.tracking)
                            .foregroundColor(ColorTokens.primaryMain)
                        Spacer()
                    }
                }
                .accessibilityIdentifier("signup_signin_link")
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
    SignUpView(
        viewModel: AuthViewModel(authService: MockAuthService()),
        showSignUp: $showSignUp
    )
}
