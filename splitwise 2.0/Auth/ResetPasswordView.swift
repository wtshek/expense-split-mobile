import SwiftUI

struct ResetPasswordView: View {
    @ObservedObject var viewModel: AuthViewModel

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: SpacingTokens.lg) {
                Spacer()
                    .frame(height: SpacingTokens.xxxxl)

                Text("Set new password")
                    .font(TypographyTokens.displayLarge.font)
                    .tracking(TypographyTokens.displayLarge.tracking)
                    .foregroundColor(ColorTokens.textPrimary)

                Text("Enter your new password")
                    .font(TypographyTokens.bodyLarge.font)
                    .tracking(TypographyTokens.bodyLarge.tracking)
                    .foregroundColor(ColorTokens.textSecondary)

                Spacer()
                    .frame(height: SpacingTokens.md)

                BMSecureTextField("New password", text: $viewModel.newPassword, accessibilityId: "resetpassword_new_password_field")

                BMSecureTextField("Confirm new password", text: $viewModel.confirmNewPassword, accessibilityId: "resetpassword_confirm_password_field")

                Spacer()
                    .frame(height: SpacingTokens.sm)

                BMButton("Update password", style: .primary) {
                    Task {
                        await viewModel.updatePassword()
                    }
                }
                .disabled(!viewModel.isResetPasswordFormValid || viewModel.isLoading)
                .opacity(!viewModel.isResetPasswordFormValid || viewModel.isLoading ? 0.6 : 1)
                .accessibilityIdentifier("resetpassword_update_button")

                Spacer()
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
    ResetPasswordView(viewModel: AuthViewModel(authService: MockAuthService()))
}
