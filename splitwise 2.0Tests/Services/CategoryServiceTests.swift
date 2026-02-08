import Testing
import Foundation
@testable import splitwise_2_0

struct CategoryServiceTests {

    @Test func defaultShouldThrowIsFalse() {
        let mock = MockCategoryService()
        #expect(mock.shouldThrow == false)
    }

    @Test func defaultCategoriesToReturnIsEmpty() {
        let mock = MockCategoryService()
        #expect(mock.categoriesToReturn.isEmpty)
    }

    @Test func fetchCategoriesReturnsConfiguredCategories() async throws {
        let mock = MockCategoryService()
        let testCategory = Category(
            id: UUID(),
            displayName: "Food & Dining",
            iconName: "fork.knife",
            colorHex: "FF6B6B",
            sortOrder: 0,
            isDefault: true
        )
        mock.categoriesToReturn = [testCategory]

        let result = try await mock.fetchCategories(for: "user-123")
        #expect(result.count == 1)
        #expect(result[0].displayName == "Food & Dining")
    }

    @Test func fetchCategoriesTracksCallCount() async throws {
        let mock = MockCategoryService()
        _ = try await mock.fetchCategories(for: "user-123")
        #expect(mock.fetchCategoriesCallCount == 1)
    }

    @Test func fetchCategoriesThrowsWhenConfigured() async {
        let mock = MockCategoryService()
        mock.shouldThrow = true

        do {
            _ = try await mock.fetchCategories(for: "user-123")
            #expect(Bool(false), "Should have thrown")
        } catch {
            #expect(error is MockCategoryServiceError)
        }
    }

    @Test func fetchCategoriesPassesUserId() async throws {
        let mock = MockCategoryService()
        _ = try await mock.fetchCategories(for: "user-abc-123")
        #expect(mock.lastFetchCategoriesUserId == "user-abc-123")
    }

    @Test func createCategoryReturnsCategory() async throws {
        let mock = MockCategoryService()
        let request = CreateCategoryRequest(
            user_id: "user-123",
            display_name: "Food & Dining",
            icon_name: "fork.knife",
            color_hex: "FF6B6B",
            sort_order: 0
        )
        let result = try await mock.createCategory(request)
        #expect(result.displayName == "Food & Dining")
    }

    @Test func createCategoryTracksRequest() async throws {
        let mock = MockCategoryService()
        let request = CreateCategoryRequest(
            user_id: "user-123",
            display_name: "Shopping",
            icon_name: "bag.fill",
            color_hex: "45B7D1",
            sort_order: 2
        )
        _ = try await mock.createCategory(request)
        #expect(mock.createCategoryCallCount == 1)
        #expect(mock.lastCreatedRequest?.display_name == "Shopping")
    }

    @Test func updateCategoryTracksCallCount() async throws {
        let mock = MockCategoryService()
        let request = UpdateCategoryRequest(display_name: "Updated")
        try await mock.updateCategory(id: "cat-123", request)
        #expect(mock.updateCategoryCallCount == 1)
    }

    @Test func deleteCategoryTracksCallCount() async throws {
        let mock = MockCategoryService()
        try await mock.deleteCategory(id: "cat-456")
        #expect(mock.deleteCategoryCallCount == 1)
        #expect(mock.lastDeletedCategoryId == "cat-456")
    }

    @Test func assignSplitCategoryTracksParameters() async throws {
        let mock = MockCategoryService()
        let request = AssignSplitCategoryRequest(
            p_expense_id: "exp-123",
            p_category_id: "cat-456"
        )
        try await mock.assignSplitCategory(request)
        #expect(mock.assignSplitCategoryCallCount == 1)
        #expect(mock.lastAssignRequest?.p_expense_id == "exp-123")
        #expect(mock.lastAssignRequest?.p_category_id == "cat-456")
    }
}
