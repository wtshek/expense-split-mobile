import Testing
import Foundation
import SwiftUI
@testable import splitwise_2_0

struct CustomCategoryTests {

    @Test func initializesWithProvidedValues() {
        let id = UUID()
        let category = CustomCategory(id: id, displayName: "Food", color: Color.red)

        #expect(category.id == id)
        #expect(category.displayName == "Food")
        #expect(category.color == Color.red)
    }

    @Test func generatesUniqueIdWhenNotProvided() {
        let category1 = CustomCategory(displayName: "Food", color: Color.red)
        let category2 = CustomCategory(displayName: "Transport", color: Color.blue)

        #expect(category1.id != category2.id)
    }

    @Test func mockCategoriesContainsFourItems() {
        #expect(CustomCategory.mockCategories.count == 4)
    }

    @Test func mockCategoriesHaveExpectedNames() {
        let names = CustomCategory.mockCategories.map(\.displayName)
        #expect(names.contains("Food & Dining"))
        #expect(names.contains("Transportation"))
        #expect(names.contains("Entertainment"))
        #expect(names.contains("Utilities"))
    }

    @Test func randomColorReturnsAColor() {
        let color = CustomCategory.randomColor()
        #expect(color != nil)
    }
}
