import SwiftUI

struct GroupDetailView: View {
    let groupId: String
    @ObservedObject var authViewModel: AuthViewModel
    @StateObject var viewModel: GroupDetailViewModel
    @State private var copied = false

    init(groupId: String, authViewModel: AuthViewModel) {
        self.groupId = groupId
        self.authViewModel = authViewModel
        let userId = authViewModel.currentUser?.idString ?? ""
        _viewModel = StateObject(wrappedValue: GroupDetailViewModel(groupId: groupId, currentUserId: userId))
    }

    #if DEBUG
    init(groupId: String, authViewModel: AuthViewModel, viewModel: GroupDetailViewModel) {
        self.groupId = groupId
        self.authViewModel = authViewModel
        _viewModel = StateObject(wrappedValue: viewModel)
    }
    #endif

    var body: some View {
        ScrollView {
            VStack(spacing: SpacingTokens.lg) {
                groupIdRow.padding(.top, -SpacingTokens.md)
                totalBalanceCard
                memberBalancesSection
                recentTransactionsSection
            }
            .padding(.horizontal, SpacingTokens.xl)
            .padding(.bottom, SpacingTokens.md)
        }
        .background(ColorTokens.backgroundPrimary)
        .navigationBarTitleDisplayMode(.inline)
        .plainBackButton(accessibilityId: "groupdetail_back_button")
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text(viewModel.groupName)
                    .bmTypography(TypographyTokens.headlineLarge)
            }
        }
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

    private var groupIdRow: some View {
        HStack(spacing: SpacingTokens.xs) {
            Text("Group ID: \(groupId)")
                .bmTypography(TypographyTokens.labelSmall)
                .foregroundColor(ColorTokens.textTertiary)
                .lineLimit(1)
            Button {
                UIPasteboard.general.string = groupId
                copied = true
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                    copied = false
                }
            } label: {
                Image(systemName: copied ? "checkmark" : "doc.on.doc")
                    .font(.system(size: 12))
                    .foregroundColor(copied ? ColorTokens.income : ColorTokens.textTertiary)
            }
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
        .accessibilityIdentifier("groupdetail_balance_card")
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

private func previewAuthViewModel() -> AuthViewModel {
    let vm = AuthViewModel(authService: MockAuthService())
    vm.currentUser = CurrentUser(id: UUID(), email: "test@example.com")
    return vm
}

private func previewGroupDetailViewModel(groupDetail: GroupDetail?) -> GroupDetailViewModel {
    let mockService = MockGroupService()
    mockService.groupDetailToReturn = groupDetail
    let vm = GroupDetailViewModel(
        groupId: groupDetail?.group.id.uuidString ?? UUID().uuidString,
        currentUserId: UUID().uuidString,
        groupService: mockService
    )
    vm.groupDetail = groupDetail
    return vm
}

private let previewCurrentUserId = UUID()

private let previewMembers: [MemberBalance] = [
    MemberBalance(userId: UUID(), displayName: "Alice", avatarUrl: nil, balanceWithUser: 25.50),
    MemberBalance(userId: UUID(), displayName: "Bob", avatarUrl: nil, balanceWithUser: -12.75),
    MemberBalance(userId: UUID(), displayName: "Charlie", avatarUrl: nil, balanceWithUser: 0),
]

private let previewTransactions: [GroupTransaction] = [
    GroupTransaction(
        id: UUID(), paidBy: previewCurrentUserId, paidByName: "You", paidByAvatar: nil,
        amount: 45.00, description: "Dinner", date: "2026-02-10T19:30:00Z",
        category: "food", splitType: "equal", yourShare: 15.00, isPayer: true
    ),
    GroupTransaction(
        id: UUID(), paidBy: UUID(), paidByName: "Alice", paidByAvatar: nil,
        amount: 30.00, description: "Uber ride", date: "2026-02-09T14:00:00Z",
        category: "transport", splitType: "equal", yourShare: 10.00, isPayer: false
    ),
    GroupTransaction(
        id: UUID(), paidBy: UUID(), paidByName: "Bob", paidByAvatar: nil,
        amount: 60.00, description: "Groceries", date: "2026-02-08T11:00:00Z",
        category: "food", splitType: "equal", yourShare: 20.00, isPayer: false
    ),
]

#Preview("New Group - No Members") {
    NavigationStack {
        GroupDetailView(
            groupId: UUID().uuidString,
            authViewModel: previewAuthViewModel(),
            viewModel: previewGroupDetailViewModel(
                groupDetail: GroupDetail(
                    group: GroupInfo(id: UUID(), name: "Weekend Trip", description: nil, createdAt: nil),
                    members: [],
                    recentTransactions: [],
                    totalBalance: 0
                )
            )
        )
    }
}

#Preview("Members - No Transactions") {
    NavigationStack {
        GroupDetailView(
            groupId: UUID().uuidString,
            authViewModel: previewAuthViewModel(),
            viewModel: previewGroupDetailViewModel(
                groupDetail: GroupDetail(
                    group: GroupInfo(id: UUID(), name: "Apartment", description: nil, createdAt: nil),
                    members: previewMembers,
                    recentTransactions: [],
                    totalBalance: 0
                )
            )
        )
    }
}

#Preview("With Transactions") {
    NavigationStack {
        GroupDetailView(
            groupId: UUID().uuidString,
            authViewModel: previewAuthViewModel(),
            viewModel: previewGroupDetailViewModel(
                groupDetail: GroupDetail(
                    group: GroupInfo(id: UUID(), name: "Road Trip 2026", description: nil, createdAt: nil),
                    members: previewMembers,
                    recentTransactions: previewTransactions,
                    totalBalance: 12.75
                )
            )
        )
    }
}
