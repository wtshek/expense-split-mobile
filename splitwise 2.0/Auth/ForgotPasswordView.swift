import SwiftUI

struct ForgotPasswordView: View {
    @ObservedObject var viewModel: AuthViewModel
    @Binding var showForgotPassword: Bool

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: SpacingTokens.lg) {
                Spacer()
                    .frame(height: SpacingTokens.xxxxl)

                Text("Forgot password")
                    .font(TypographyTokens.displayLarge.font)
                    .tracking(TypographyTokens.displayLarge.tracking)
                    .foregroundColor(ColorTokens.textPrimary)

                Text("Enter your email to receive a reset link")
                    .font(TypographyTokens.bodyLarge.font)
                    .tracking(TypographyTokens.bodyLarge.tracking)
                    .foregroundColor(ColorTokens.black)

                Spacer()
                    .frame(height: SpacingTokens.md)

                BMTextField("Email address", text: $viewModel.email)
                    .keyboardType(.emailAddress)
                    .textContentType(.emailAddress)
                    .autocapitalization(.none)
                    .accessibilityIdentifier("forgotpassword_email_field")

                if viewModel.resetEmailSent {
                    Text("If you registered with this email, please check the email for the reset link")
                        .font(TypographyTokens.bodyMedium.font)
                        .tracking(TypographyTokens.caption.tracking)
                        .foregroundColor(ColorTokens.success)
                        .accessibilityIdentifier("forgotpassword_success_text")
                } else {
                    BMButton("Send reset link", style: .primary) {
                        Task {
                            await viewModel.requestPasswordReset()
                        }
                    }
                    .disabled(!viewModel.isValidEmail || viewModel.isLoading)
                    .opacity(!viewModel.isValidEmail || viewModel.isLoading ? 0.6 : 1)
                    .accessibilityIdentifier("forgotpassword_send_button")
                }

                Spacer()

                Button {
                    showForgotPassword = false
                    viewModel.resetEmailSent = false
                } label: {
                    HStack {
                        Spacer()
                        Text("Back to sign in")
                            .font(TypographyTokens.bodyMedium.font)
                            .tracking(TypographyTokens.bodyMedium.tracking)
                            .foregroundColor(ColorTokens.primaryMain)
                        Spacer()
                    }
                }
                .accessibilityIdentifier("forgotpassword_back_link")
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
    @Previewable @State var showForgotPassword = true
    ForgotPasswordView(
        viewModel: AuthViewModel(authService: MockAuthService()),
        showForgotPassword: $showForgotPassword
    )
}
