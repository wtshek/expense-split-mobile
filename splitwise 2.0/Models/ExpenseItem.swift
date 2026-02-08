import Foundation

struct ExpenseItem: Identifiable {
    var id: UUID = UUID()
    var amount: String = ""
    var selectedCategory: Category? = nil
    var note: String = ""
    var splitMethod: SplitMethod = .equal
    var percentageSplits: [String: String] = [:]
    var exactSplits: [String: String] = [:]
    var showSplitDetails: Bool = false
}
