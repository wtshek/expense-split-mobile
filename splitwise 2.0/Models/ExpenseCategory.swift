import SwiftUI

enum ExpenseCategory: CaseIterable, Identifiable, Hashable {
    case foodAndDining
    case transportation
    case shopping
    case entertainment
    case billsAndUtilities
    case health
    case travel
    case other

    var id: Self { self }

    var displayName: String {
        switch self {
        case .foodAndDining: return "Food & Dining"
        case .transportation: return "Transportation"
        case .shopping: return "Shopping"
        case .entertainment: return "Entertainment"
        case .billsAndUtilities: return "Bills & Utilities"
        case .health: return "Health"
        case .travel: return "Travel"
        case .other: return "Other"
        }
    }

    var iconName: String {
        switch self {
        case .foodAndDining: return "fork.knife"
        case .transportation: return "car.fill"
        case .shopping: return "bag.fill"
        case .entertainment: return "film.fill"
        case .billsAndUtilities: return "bolt.fill"
        case .health: return "heart.fill"
        case .travel: return "airplane"
        case .other: return "ellipsis.circle.fill"
        }
    }

    var apiName: String {
        displayName
    }

    static func from(apiName: String) -> ExpenseCategory {
        switch apiName {
        case "Food & Dining": return .foodAndDining
        case "Transportation": return .transportation
        case "Shopping": return .shopping
        case "Entertainment": return .entertainment
        case "Bills & Utilities": return .billsAndUtilities
        case "Health": return .health
        case "Travel": return .travel
        default: return .other
        }
    }

    var color: Color {
        switch self {
        case .foodAndDining: return ColorTokens.categoryFoodAndDining
        case .transportation: return ColorTokens.categoryTransportation
        case .shopping: return ColorTokens.categoryShopping
        case .entertainment: return ColorTokens.categoryEntertainment
        case .billsAndUtilities: return ColorTokens.categoryBillsAndUtilities
        case .health: return ColorTokens.categoryHealth
        case .travel: return ColorTokens.categoryTravel
        case .other: return ColorTokens.categoryOther
        }
    }
}
