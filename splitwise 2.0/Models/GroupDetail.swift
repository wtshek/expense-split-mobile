import Foundation

struct GroupDetail: Codable, Sendable, Equatable {
    let group: GroupInfo
    let members: [MemberBalance]
    let recentTransactions: [GroupTransaction]
    let totalBalance: Decimal

    enum CodingKeys: String, CodingKey {
        case group, members
        case recentTransactions = "recent_transactions"
        case totalBalance = "total_balance"
    }
}

struct GroupInfo: Codable, Sendable, Equatable {
    let id: UUID
    let name: String
    let description: String?
    let createdAt: String?

    enum CodingKeys: String, CodingKey {
        case id, name, description
        case createdAt = "created_at"
    }
}

struct MemberBalance: Codable, Sendable, Identifiable, Equatable {
    let userId: UUID
    let displayName: String?
    let avatarUrl: String?
    let balanceWithUser: Decimal

    var id: UUID { userId }

    enum CodingKeys: String, CodingKey {
        case userId = "user_id"
        case displayName = "display_name"
        case avatarUrl = "avatar_url"
        case balanceWithUser = "balance_with_user"
    }
}
