import SwiftUI

struct GroupsView: View {
    @ObservedObject var authViewModel: AuthViewModel
    @StateObject var viewModel: GroupListViewModel
    @State private var showCreateGroup = false
    @State private var showCreatedGroup = false
    @State private var createdGroupId: String = ""

    init(authViewModel: AuthViewModel) {
        self.authViewModel = authViewModel
        let userId = authViewModel.currentUser?.idString ?? ""
        _viewModel = StateObject(wrappedValue: GroupListViewModel(currentUserId: userId))
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                if !viewModel.hasLoaded {
                    Spacer()
                    ProgressView()
                    Spacer()
                } else if viewModel.groups.isEmpty {
                    GroupsEmptyStateView {
                        showCreateGroup = true
                    }
                } else {
                    overallBalanceSummary
                    groupsList
                }
            }
            .accessibilityIdentifier("groups_view")
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(ColorTokens.backgroundPrimary)
            .navigationTitle("Groups")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showCreateGroup = true
                    } label: {
                        Image(systemName: "plus")
                            .foregroundColor(ColorTokens.primaryMain)
                    }
                }
            }
            .sheet(isPresented: $showCreateGroup, onDismiss: {
                Task { await viewModel.fetchGroups() }
            }) {
                CreateGroupView(
                    currentUserId: authViewModel.currentUser?.idString ?? "",
                    onCancel: {
                        showCreateGroup = false
                    },
                    onGroupCreated: { groupId in
                        createdGroupId = groupId
                        showCreateGroup = false
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                            showCreatedGroup = true
                        }
                    }
                )
            }
            .navigationDestination(isPresented: $showCreatedGroup) {
                GroupDetailView(groupId: createdGroupId, authViewModel: authViewModel)
            }
            .task {
                await viewModel.fetchGroups()
            }
            .refreshable {
                await viewModel.fetchGroups()
            }
            .alert("Error", isPresented: $viewModel.showError) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(viewModel.errorMessage ?? "An unexpected error occurred.")
            }
        }
    }

    private var overallBalanceSummary: some View {
        VStack(spacing: SpacingTokens.sm) {
            HStack {
                VStack(alignment: .leading, spacing: SpacingTokens.xxs) {
                    Text("Overall Balance")
                        .bmTypography(TypographyTokens.labelSmall)
                        .foregroundColor(ColorTokens.textTertiary)
                    Text(formattedBalance(viewModel.overallBalance))
                        .bmTypography(TypographyTokens.displaySmall)
                        .foregroundColor(balanceColor(viewModel.overallBalance))
                }
                Spacer()
            }

            HStack(spacing: SpacingTokens.xl) {
                VStack(alignment: .leading, spacing: SpacingTokens.xxs) {
                    Text("You are owed")
                        .bmTypography(TypographyTokens.labelSmall)
                        .foregroundColor(ColorTokens.textTertiary)
                    Text(formattedBalance(viewModel.totalOwedToYou))
                        .bmTypography(TypographyTokens.headlineSmall)
                        .foregroundColor(ColorTokens.income)
                }
                VStack(alignment: .leading, spacing: SpacingTokens.xxs) {
                    Text("You owe")
                        .bmTypography(TypographyTokens.labelSmall)
                        .foregroundColor(ColorTokens.textTertiary)
                    Text(formattedBalance(abs(viewModel.totalYouOwe)))
                        .bmTypography(TypographyTokens.headlineSmall)
                        .foregroundColor(ColorTokens.expense)
                }
                Spacer()
            }
        }
        .padding(.horizontal, SpacingTokens.xl)
        .padding(.vertical, SpacingTokens.lg)
    }

    private var groupsList: some View {
        ScrollView {
            LazyVStack(spacing: SpacingTokens.sm) {
                ForEach(viewModel.groups) { group in
                    groupCard(group)
                }
            }
            .padding(.horizontal, SpacingTokens.xl)
            .padding(.vertical, SpacingTokens.sm)
        }
    }

    private func balanceColor(_ balance: Decimal) -> Color {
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
    GroupsView(authViewModel: {
        let vm = AuthViewModel(authService: MockAuthService())
        vm.currentUser = CurrentUser(id: UUID(), email: "test@example.com")
        return vm
    }())
}
