import SwiftUI

struct GroupDetailView: View {
    let groupId: String
    @ObservedObject var authViewModel: AuthViewModel
    @StateObject var viewModel: GroupDetailViewModel

    init(groupId: String, authViewModel: AuthViewModel) {
        self.groupId = groupId
        self.authViewModel = authViewModel
        let userId = authViewModel.currentUser?.idString ?? ""
        _viewModel = StateObject(wrappedValue: GroupDetailViewModel(groupId: groupId, currentUserId: userId))
    }

    var body: some View {
        ScrollView {
            VStack(spacing: SpacingTokens.lg) {
                totalBalanceCard
                memberBalancesSection
                recentTransactionsSection
            }
            .padding(.horizontal, SpacingTokens.xl)
            .padding(.vertical, SpacingTokens.md)
        }
        .background(ColorTokens.backgroundPrimary)
        .navigationTitle(viewModel.groupName)
        .navigationBarTitleDisplayMode(.inline)
        .task {
            await viewModel.fetchGroupDetail()
        }
        .refreshable {
            await viewModel.fetchGroupDetail()
        }
        .alert("Error", isPresented: $viewModel.showError) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(viewModel.errorMessage ?? "An unexpected error occurred.")
        }
    }

    private var totalBalanceCard: some View {
        VStack(spacing: SpacingTokens.xs) {
            Text("Your Balance")
                .bmTypography(TypographyTokens.labelSmall)
                .foregroundColor(ColorTokens.textTertiary)
            if let detail = viewModel.groupDetail {
                Text(formattedBalance(detail.totalBalance))
                    .bmTypography(TypographyTokens.displayMedium)
                    .foregroundColor(balanceColor(detail.totalBalance))
            }
        }
        .frame(maxWidth: .infinity)
        .padding(SpacingTokens.xl)
        .background(ColorTokens.backgroundSecondary)
        .cornerRadius(BorderRadiusTokens.lg)
    }

    func balanceColor(_ balance: Decimal) -> Color {
        if balance > 0 { return ColorTokens.income }
        if balance < 0 { return ColorTokens.expense }
        return ColorTokens.neutral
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
        GroupDetailView(
            groupId: UUID().uuidString,
            authViewModel: {
                let vm = AuthViewModel(authService: MockAuthService())
                vm.currentUser = CurrentUser(id: UUID(), email: "test@example.com")
                return vm
            }()
        )
    }
}
