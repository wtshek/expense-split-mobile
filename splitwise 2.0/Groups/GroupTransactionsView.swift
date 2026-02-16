import SwiftUI

struct GroupTransactionsView: View {
    let groupId: String
    @ObservedObject var authViewModel: AuthViewModel
    @StateObject var viewModel: GroupTransactionsViewModel

    init(groupId: String, authViewModel: AuthViewModel, members: [MemberBalance]) {
        self.groupId = groupId
        self.authViewModel = authViewModel
        let userId = authViewModel.currentUser?.idString ?? ""
        _viewModel = StateObject(wrappedValue: GroupTransactionsViewModel(
            groupId: groupId,
            currentUserId: userId,
            members: members
        ))
    }

    var body: some View {
        VStack(spacing: 0) {
            filterBar
            transactionList
        }
        .accessibilityIdentifier("grouptransactions_view")
        .background(ColorTokens.backgroundPrimary)
        .navigationTitle("Transactions")
        .navigationBarTitleDisplayMode(.inline)
        .plainBackButton(accessibilityId: "grouptransactions_back_button")
        .task {
            await viewModel.fetchTransactions()
        }
        .refreshable {
            await viewModel.fetchTransactions()
        }
        .alert("Error", isPresented: $viewModel.showError) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(viewModel.errorMessage ?? "An unexpected error occurred.")
        }
    }

    func formattedBalance(_ amount: Decimal) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "USD"
        return formatter.string(from: amount as NSDecimalNumber) ?? "$0.00"
    }
}

#Preview {
    NavigationStack {
        GroupTransactionsView(
            groupId: UUID().uuidString,
            authViewModel: {
                let vm = AuthViewModel(authService: MockAuthService())
                vm.currentUser = CurrentUser(id: UUID(), email: "test@example.com")
                return vm
            }(),
            members: [
                MemberBalance(
                    userId: UUID(),
                    displayName: "Alice",
                    avatarUrl: nil,
                    balanceWithUser: 25.50
                ),
                MemberBalance(
                    userId: UUID(),
                    displayName: "Bob",
                    avatarUrl: nil,
                    balanceWithUser: -10.00
                )
            ]
        )
    }
}
