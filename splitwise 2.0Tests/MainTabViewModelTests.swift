import Testing
import Foundation
@testable import splitwise_2_0

@MainActor
struct MainTabViewModelTests {

    // MARK: - Default State

    @Test func defaultSelectedTabIsHome() {
        let vm = MainTabViewModel()
        #expect(vm.selectedTab == "home")
    }

    @Test func defaultShowAddExpenseIsFalse() {
        let vm = MainTabViewModel()
        #expect(vm.showAddExpense == false)
    }

    // MARK: - Tab Selection

    @Test func canSelectStatsTab() {
        let vm = MainTabViewModel()
        vm.selectedTab = "stats"
        #expect(vm.selectedTab == "stats")
    }

    @Test func canSelectGroupsTab() {
        let vm = MainTabViewModel()
        vm.selectedTab = "groups"
        #expect(vm.selectedTab == "groups")
    }

    @Test func canSelectSettingsTab() {
        let vm = MainTabViewModel()
        vm.selectedTab = "settings"
        #expect(vm.selectedTab == "settings")
    }

    // MARK: - Add Expense Sheet

    @Test func showAddExpenseSetsFlag() {
        let vm = MainTabViewModel()
        vm.showAddExpense = true
        #expect(vm.showAddExpense == true)
    }

    @Test func selectingAddExpenseTabDoesNotChangeSelectedTab() {
        let vm = MainTabViewModel()
        vm.selectedTab = "stats"
        vm.onAddExpenseTap()
        #expect(vm.selectedTab == "stats")
        #expect(vm.showAddExpense == true)
    }

    @Test func defaultExpenseListRefreshIdIsNotNil() {
        let vm = MainTabViewModel()
        #expect(vm.expenseListRefreshId != UUID(uuidString: "00000000-0000-0000-0000-000000000000"))
    }

    @Test func onAddExpenseDismissedChangesRefreshId() {
        let vm = MainTabViewModel()
        let originalId = vm.expenseListRefreshId
        vm.onAddExpenseDismissed()
        #expect(vm.expenseListRefreshId != originalId)
    }
}
