import Testing
import Foundation
@testable import splitwise_2_0

struct CategoryModelsTests {

    @Test func categoryResponseToCategoryMapsCorrectly() {
        let response = CategoryResponse(
            id: UUID(uuidString: "a1b2c3d4-e5f6-7890-abcd-ef1234567890")!,
            user_id: UUID(uuidString: "b2c3d4e5-f6a7-8901-bcde-f12345678901")!,
            display_name: "Food & Dining",
            icon_name: "fork.knife",
            color_hex: "FF6B6B",
            sort_order: 0,
            is_default: true
        )
        let category = response.toCategory()
        #expect(category.id == response.id)
        #expect(category.displayName == "Food & Dining")
        #expect(category.iconName == "fork.knife")
        #expect(category.colorHex == "FF6B6B")
        #expect(category.sortOrder == 0)
        #expect(category.isDefault == true)
    }

    @Test func createCategoryRequestEncodesToCorrectKeys() throws {
        let request = CreateCategoryRequest(
            user_id: "user-123",
            display_name: "Food & Dining",
            icon_name: "fork.knife",
            color_hex: "FF6B6B",
            sort_order: 0
        )
        let data = try JSONEncoder().encode(request)
        let json = try JSONSerialization.jsonObject(with: data) as! [String: Any]

        #expect(json["user_id"] as? String == "user-123")
        #expect(json["display_name"] as? String == "Food & Dining")
        #expect(json["icon_name"] as? String == "fork.knife")
        #expect(json["color_hex"] as? String == "FF6B6B")
        #expect(json["sort_order"] as? Int == 0)
    }

    @Test func updateCategoryRequestEncodesOnlyNonNilFields() throws {
        let request = UpdateCategoryRequest(display_name: "Updated Name")
        let data = try JSONEncoder().encode(request)
        let json = try JSONSerialization.jsonObject(with: data) as! [String: Any]

        #expect(json["display_name"] as? String == "Updated Name")
        // nil fields should not be present
        #expect(json["icon_name"] == nil)
        #expect(json["color_hex"] == nil)
        #expect(json["sort_order"] == nil)
    }

    @Test func assignSplitCategoryRequestEncodesCorrectly() throws {
        let request = AssignSplitCategoryRequest(
            p_expense_id: "exp-123",
            p_category_id: "cat-456"
        )
        let data = try JSONEncoder().encode(request)
        let json = try JSONSerialization.jsonObject(with: data) as! [String: Any]

        #expect(json["p_expense_id"] as? String == "exp-123")
        #expect(json["p_category_id"] as? String == "cat-456")
    }
}
