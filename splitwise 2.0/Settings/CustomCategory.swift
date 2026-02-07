import SwiftUI

struct CustomCategory: Identifiable, Equatable {
    let id: UUID
    var displayName: String
    var color: Color

    init(id: UUID = UUID(), displayName: String, color: Color) {
        self.id = id
        self.displayName = displayName
        self.color = color
    }

    static func randomColor() -> Color {
        let colors: [Color] = [
            Color(hex: "FF6B6B"),
            Color(hex: "4ECDC4"),
            Color(hex: "45B7D1"),
            Color(hex: "96CEB4"),
            Color(hex: "DDA0DD"),
            Color(hex: "F7DC6F"),
            Color(hex: "BB8FCE"),
            Color(hex: "85929E"),
            Color(hex: "F39C12"),
            Color(hex: "2ECC71"),
            Color(hex: "3498DB"),
            Color(hex: "E74C3C")
        ]
        return colors.randomElement() ?? Color(hex: "85929E")
    }

    static let mockCategories: [CustomCategory] = [
        CustomCategory(displayName: "Food & Dining", color: Color(hex: "FF6B6B")),
        CustomCategory(displayName: "Transportation", color: Color(hex: "4ECDC4")),
        CustomCategory(displayName: "Entertainment", color: Color(hex: "9B59B6")),
        CustomCategory(displayName: "Utilities", color: Color(hex: "3498DB"))
    ]
}
