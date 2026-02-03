import SwiftUI

struct MainTabView: View {
    @ObservedObject var authViewModel: AuthViewModel
    @StateObject private var viewModel = MainTabViewModel()

    var body: some View {
        ZStack(alignment: .bottom) {
            tabContent
                .frame(maxWidth: .infinity, maxHeight: .infinity)

            BMTabBar(
                selectedItem: $viewModel.selectedTab,
                onAddExpenseTap: { viewModel.onAddExpenseTap() }
            )
        }
        .ignoresSafeArea(.keyboard)
        .sheet(isPresented: $viewModel.showAddExpense) {
            AddExpenseView()
        }
    }

    @ViewBuilder
    private var tabContent: some View {
        switch viewModel.selectedTab {
        case "home":
            ExpenseListView()
        case "stats":
            StatsView()
        case "groups":
            GroupsView()
        case "settings":
            SettingsView(authViewModel: authViewModel)
        default:
            ExpenseListView()
        }
    }
}

#Preview {
    MainTabView(authViewModel: AuthViewModel())
}
