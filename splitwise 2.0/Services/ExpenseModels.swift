import Foundation

nonisolated struct PersonalExpenseRequest: Codable, Sendable {
    let p_user_id: String
    let p_amount: Double
    let p_category: String
    let p_description: String
    let p_date: String
    let p_currency: String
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
