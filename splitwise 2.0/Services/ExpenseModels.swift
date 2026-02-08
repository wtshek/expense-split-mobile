import Foundation

nonisolated struct PersonalExpenseRequest: Codable, Sendable {
    let p_user_id: String
    let p_amount: Double
    let p_category: String
    let p_description: String
    let p_date: String
    let p_currency: String
    let p_category_id: String?
}

nonisolated struct SplitParticipant: Codable, Sendable {
    let user_id: String
    let percentage: Double?
    let amount: Double?
}

nonisolated struct SplitExpenseRequest: Codable, Sendable {
    let p_user_id: String
    let p_amount: Double
    let p_category: String
    let p_description: String
    let p_date: String
    let p_currency: String
    let p_split_type: String
    let p_participants: [SplitParticipant]
    let p_group_id: String
}

nonisolated struct BatchPersonalExpenseItem: Codable, Sendable {
    let amount: Double
    let category: String
    let description: String
    let date: String
    let currency: String
    let category_id: String?
}

nonisolated struct BatchPersonalExpenseRequest: Codable, Sendable {
    let p_user_id: String
    let p_expenses: [BatchPersonalExpenseItem]
}

nonisolated struct BatchSplitExpenseItem: Codable, Sendable {
    let amount: Double
    let category: String
    let description: String
    let split_type: String
    let participants: [SplitParticipant]
    let category_id: String?
}

nonisolated struct BatchSplitExpenseRequest: Codable, Sendable {
    let p_user_id: String
    let p_date: String
    let p_currency: String
    let p_group_id: String
    let p_expenses: [BatchSplitExpenseItem]
}

nonisolated struct ExpenseDetail: Codable, Sendable {
    let expense: ExpenseDetailData
    let splits: [ExpenseSplitDetail]
}

nonisolated struct ExpenseDetailData: Codable, Sendable {
    let id: UUID
    let paid_by: UUID
    let amount: Double
    let currency: String?
    let category: String?
    let description: String?
    let date: String?
    let split_type: String?
    let group_id: UUID?
}

nonisolated struct ExpenseSplitDetail: Codable, Sendable {
    let user_id: UUID
    let display_name: String?
    let amount: Double
    let percentage: Double?
    let is_settled: Bool
}

nonisolated struct UpdateExpenseRequest: Codable, Sendable {
    let p_expense_id: String
    let p_amount: Double
    let p_category: String
    let p_description: String
    let p_date: String
    let p_currency: String
    let p_split_type: String?
    let p_participants: [SplitParticipant]?
    let p_group_id: String?
}

nonisolated struct DeleteExpenseRequest: Codable, Sendable {
    let p_expense_id: String
}
