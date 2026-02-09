import Foundation

struct GroupTransaction: Codable, Sendable, Identifiable, Equatable {
    let id: UUID
    let paidBy: UUID
    let paidByName: String
    let paidByAvatar: String?
    let amount: Decimal
    let description: String
    let date: String
    let category: String
    let splitType: String
    let yourShare: Decimal
    let isPayer: Bool

    enum CodingKeys: String, CodingKey {
        case id, amount, description, date, category
        case paidBy = "paid_by"
        case paidByName = "paid_by_name"
        case paidByAvatar = "paid_by_avatar"
        case splitType = "split_type"
        case yourShare = "your_share"
        case isPayer = "is_payer"
    }
}

struct GroupTransactionsResponse: Codable, Sendable, Equatable {
    let transactions: [GroupTransaction]
    let hasMore: Bool
    let totalCount: Int?

    enum CodingKeys: String, CodingKey {
        case transactions
        case hasMore = "has_more"
        case totalCount = "total_count"
    }
}
