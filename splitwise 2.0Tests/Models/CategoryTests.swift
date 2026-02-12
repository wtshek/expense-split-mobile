import Testing
import Foundation
import SwiftUI
@testable import splitwise_2_0

struct CategoryTests {

    private static let testId = UUID(uuidString: "a1b2c3d4-e5f6-7890-abcd-ef1234567890")!

    private static var sampleCategory: splitwise_2_0.Category {
        splitwise_2_0.Category(
            id: testId,
            displayName: "Food & Dining",
            iconName: "fork.knife",
            colorHex: "FF6B6B",
            sortOrder: 0,
            isDefault: true
        )
    }

    @Test func storesAllProperties() {
        let category = Self.sampleCategory
        #expect(category.id == Self.testId)
        #expect(category.displayName == "Food & Dining")
        #expect(category.iconName == "fork.knife")
        #expect(category.colorHex == "FF6B6B")
        #expect(category.sortOrder == 0)
        #expect(category.isDefault == true)
    }

    @Test func colorReturnsCorrectColorFromHex() {
        let category = Self.sampleCategory
        let expectedColor = Color(hex: "FF6B6B")
        #expect(category.color == expectedColor)
    }

    @Test func conformsToIdentifiable() {
        let category = Self.sampleCategory
        let id: UUID = category.id
        #expect(id == Self.testId)
    }

    @Test func conformsToEquatable() {
        let category1 = Self.sampleCategory
        let category2 = splitwise_2_0.Category(
            id: Self.testId,
            displayName: "Food & Dining",
            iconName: "fork.knife",
            colorHex: "FF6B6B",
            sortOrder: 0,
            isDefault: true
        )
        #expect(category1 == category2)
    }

    @Test func conformsToHashable() {
        let category = Self.sampleCategory
        var set = Set<splitwise_2_0.Category>()
        set.insert(category)
        #expect(set.contains(category))
    }

    @Test func notEqualWithDifferentId() {
        let category1 = Self.sampleCategory
        let category2 = splitwise_2_0.Category(
            id: UUID(),
            displayName: "Food & Dining",
            iconName: "fork.knife",
            colorHex: "FF6B6B",
            sortOrder: 0,
            isDefault: true
        )
        #expect(category1 != category2)
    }
}
