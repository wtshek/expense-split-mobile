import SwiftUI
import Combine

@MainActor
class MainTabViewModel: ObservableObject {
    @Published var selectedTab: String = "home"
    @Published var showAddExpense: Bool = false

    func onAddExpenseTap() {
        showAddExpense = true
    }
}

