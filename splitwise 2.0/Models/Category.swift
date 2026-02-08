import SwiftUI

struct Category: Identifiable, Equatable, Hashable {
    let id: UUID
    var displayName: String
    var iconName: String
    var colorHex: String
    var sortOrder: Int
    var isDefault: Bool

    var color: Color {
        Color(hex: colorHex)
    }
}
