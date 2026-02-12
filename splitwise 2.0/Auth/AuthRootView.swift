import SwiftUI

struct AuthRootView: View {
    @ObservedObject var viewModel: AuthViewModel
    @State private var showSignUp = false

    var body: some View {
        Group {
            if viewModel.isAuthenticated {
                MainTabView(authViewModel: viewModel)
            } else if viewModel.showResetPassword {
                ResetPasswordView(viewModel: viewModel)
            } else if viewModel.showForgotPassword {
                ForgotPasswordView(viewModel: viewModel, showForgotPassword: $viewModel.showForgotPassword)
            } else if showSignUp {
                SignUpView(viewModel: viewModel, showSignUp: $showSignUp)
            } else {
                LoginView(viewModel: viewModel, showSignUp: $showSignUp)
            }
        }
        .task {
            if CommandLine.arguments.contains("--ui-testing") {
                await viewModel.signOut()
                return
            }
            await viewModel.checkSession()
        }
    }
}

#Preview {
    AuthRootView(viewModel: AuthViewModel(authService: MockAuthService()))
}
