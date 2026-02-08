import Foundation
import Supabase

protocol CategoryServiceProtocol: Sendable {
    func fetchCategories(for userId: String) async throws -> [Category]
    func createCategory(_ request: CreateCategoryRequest) async throws -> Category
    func updateCategory(id: String, _ request: UpdateCategoryRequest) async throws
    func deleteCategory(id: String) async throws
    func assignSplitCategory(_ request: AssignSplitCategoryRequest) async throws
}

struct SupabaseCategoryService: CategoryServiceProtocol {
    func fetchCategories(for userId: String) async throws -> [Category] {
        let responses: [CategoryResponse] = try await supabase
            .from("categories")
            .select()
            .eq("user_id", value: userId)
            .order("sort_order", ascending: true)
            .execute()
            .value
        return responses.map { $0.toCategory() }
    }

    func createCategory(_ request: CreateCategoryRequest) async throws -> Category {
        let response: CategoryResponse = try await supabase
            .from("categories")
            .insert(request)
            .select()
            .single()
            .execute()
            .value
        return response.toCategory()
    }

    func updateCategory(id: String, _ request: UpdateCategoryRequest) async throws {
        try await supabase
            .from("categories")
            .update(request)
            .eq("id", value: id)
            .execute()
    }

    func deleteCategory(id: String) async throws {
        try await supabase
            .from("categories")
            .delete()
            .eq("id", value: id)
            .execute()
    }

    func assignSplitCategory(_ request: AssignSplitCategoryRequest) async throws {
        try await supabase.rpc("assign_split_category", params: request).execute()
    }
}

enum MockCategoryServiceError: Error {
    case forced
}

final class MockCategoryService: CategoryServiceProtocol, @unchecked Sendable {
    var shouldThrow = false
    var categoriesToReturn: [Category] = []

    var fetchCategoriesCallCount = 0
    var lastFetchCategoriesUserId: String?

    var createCategoryCallCount = 0
    var lastCreatedRequest: CreateCategoryRequest?

    var updateCategoryCallCount = 0
    var lastUpdatedCategoryId: String?

    var deleteCategoryCallCount = 0
    var lastDeletedCategoryId: String?

    var assignSplitCategoryCallCount = 0
    var lastAssignRequest: AssignSplitCategoryRequest?

    func fetchCategories(for userId: String) async throws -> [Category] {
        if shouldThrow { throw MockCategoryServiceError.forced }
        fetchCategoriesCallCount += 1
        lastFetchCategoriesUserId = userId
        return categoriesToReturn
    }

    func createCategory(_ request: CreateCategoryRequest) async throws -> Category {
        if shouldThrow { throw MockCategoryServiceError.forced }
        createCategoryCallCount += 1
        lastCreatedRequest = request
        return Category(
            id: UUID(),
            displayName: request.display_name,
            iconName: request.icon_name,
            colorHex: request.color_hex,
            sortOrder: request.sort_order,
            isDefault: false
        )
    }

    func updateCategory(id: String, _ request: UpdateCategoryRequest) async throws {
        if shouldThrow { throw MockCategoryServiceError.forced }
        updateCategoryCallCount += 1
        lastUpdatedCategoryId = id
    }

    func deleteCategory(id: String) async throws {
        if shouldThrow { throw MockCategoryServiceError.forced }
        deleteCategoryCallCount += 1
        lastDeletedCategoryId = id
    }

    func assignSplitCategory(_ request: AssignSplitCategoryRequest) async throws {
        if shouldThrow { throw MockCategoryServiceError.forced }
        assignSplitCategoryCallCount += 1
        lastAssignRequest = request
    }
}
