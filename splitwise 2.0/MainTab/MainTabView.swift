import SwiftUI

struct MainTabView: View {
    @ObservedObject var authViewModel: AuthViewModel
    @StateObject private var viewModel = MainTabViewModel()

    var body: some View {
        ZStack(alignment: .bottom) {
            tabContent
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .accessibilityIdentifier("main_tab_view")

            BMTabBar(
                selectedItem: $viewModel.selectedTab,
                onAddExpenseTap: { viewModel.onAddExpenseTap() }
            )
        }
        .ignoresSafeArea(.keyboard)
        .sheet(isPresented: $viewModel.showAddExpense, onDismiss: {
            viewModel.onAddExpenseDismissed()
        }) {
            AddExpenseView(authViewModel: authViewModel)
                .id(authViewModel.currentUser?.idString)
        }
    }

    @ViewBuilder
    private var tabContent: some View {
        switch viewModel.selectedTab {
        case "home":
            ExpenseListView(authViewModel: authViewModel, refreshTrigger: viewModel.expenseListRefreshId)
                .id(authViewModel.currentUser?.idString)
        case "stats":
            StatsView()
        case "groups":
            GroupsView(authViewModel: authViewModel)
                .id(authViewModel.currentUser?.idString)
        case "settings":
            SettingsView(authViewModel: authViewModel)
        default:
            ExpenseListView(authViewModel: authViewModel, refreshTrigger: viewModel.expenseListRefreshId)
                .id(authViewModel.currentUser?.idString)
        }
    }
}

#Preview {
    MainTabView(authViewModel: AuthViewModel())
}
