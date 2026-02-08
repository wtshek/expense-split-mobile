import Foundation

struct CategoryResponse: Codable {
    let id: UUID
    let user_id: UUID
    let display_name: String
    let icon_name: String
    let color_hex: String
    let sort_order: Int
    let is_default: Bool

    func toCategory() -> Category {
        Category(
            id: id,
            displayName: display_name,
            iconName: icon_name,
            colorHex: color_hex,
            sortOrder: sort_order,
            isDefault: is_default
        )
    }
}

nonisolated struct CreateCategoryRequest: Codable, Sendable {
    let user_id: String
    let display_name: String
    let icon_name: String
    let color_hex: String
    let sort_order: Int
}

struct UpdateCategoryRequest: Codable, Sendable {
    let display_name: String?
    let icon_name: String?
    let color_hex: String?
    let sort_order: Int?

    init(
        display_name: String? = nil,
        icon_name: String? = nil,
        color_hex: String? = nil,
        sort_order: Int? = nil
    ) {
        self.display_name = display_name
        self.icon_name = icon_name
        self.color_hex = color_hex
        self.sort_order = sort_order
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        if let display_name { try container.encode(display_name, forKey: .display_name) }
        if let icon_name { try container.encode(icon_name, forKey: .icon_name) }
        if let color_hex { try container.encode(color_hex, forKey: .color_hex) }
        if let sort_order { try container.encode(sort_order, forKey: .sort_order) }
    }

    private enum CodingKeys: String, CodingKey {
        case display_name, icon_name, color_hex, sort_order
    }
}

nonisolated struct AssignSplitCategoryRequest: Codable, Sendable {
    let p_expense_id: String
    let p_category_id: String
}
