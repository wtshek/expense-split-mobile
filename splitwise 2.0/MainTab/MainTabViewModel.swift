import SwiftUI
import Combine

@MainActor
class MainTabViewModel: ObservableObject {
    @Published var selectedTab: String = "home"
    @Published var showAddExpense: Bool = false
    @Published var expenseListRefreshId: UUID = UUID()

    func onAddExpenseTap() {
        showAddExpense = true
    }

    func onAddExpenseDismissed() {
        expenseListRefreshId = UUID()
    }
}

