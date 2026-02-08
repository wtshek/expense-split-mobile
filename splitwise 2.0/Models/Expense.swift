import Foundation

struct Expense: Identifiable, Equatable {
    let id: UUID
    let amount: Double
    let category: Category?
    let description: String
    let date: Date
    let currency: String
}
