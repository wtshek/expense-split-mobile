import Foundation

enum BalanceStatus: Equatable {
    case youAreOwed
    case youOwe
    case settled
}

struct GroupWithBalance: Codable, Sendable, Identifiable, Equatable {
    let id: UUID
    let name: String
    let description: String?
    let memberCount: Int
    let netBalance: Decimal
    let currency: String

    var balanceStatus: BalanceStatus {
        if netBalance > 0 { return .youAreOwed }
        if netBalance < 0 { return .youOwe }
        return .settled
    }

    enum CodingKeys: String, CodingKey {
        case id, name, description, currency
        case memberCount = "member_count"
        case netBalance = "net_balance"
    }
}
