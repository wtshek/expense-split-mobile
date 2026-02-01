import SwiftUI

struct AuthRootView: View {
    @StateObject private var viewModel = AuthViewModel()
    @State private var showSignUp = false

    var body: some View {
        Group {
            if viewModel.isAuthenticated {
                ExpenseListView()
            } else if showSignUp {
                SignUpView(viewModel: viewModel, showSignUp: $showSignUp)
            } else {
                LoginView(viewModel: viewModel, showSignUp: $showSignUp)
            }
        }
        .task {
            await viewModel.checkSession()
        }
    }
}
