import Foundation

enum SplitMethod: CaseIterable, Identifiable, Hashable {
    case equal
    case exact
    case percentage

    var id: Self { self }

    var displayName: String {
        switch self {
        case .equal: return "Equal"
        case .exact: return "Exact Amounts"
        case .percentage: return "Percentage"
        }
    }

    var apiName: String {
        switch self {
        case .equal: return "equal"
        case .exact: return "exact"
        case .percentage: return "percentage"
        }
    }
}
