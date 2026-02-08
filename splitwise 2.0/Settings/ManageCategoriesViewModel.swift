import SwiftUI
import Combine

@MainActor
class ManageCategoriesViewModel: ObservableObject {
    @Published var categories: [Category] = []
    @Published var showModal: Bool = false
    @Published var editingCategory: Category?
    @Published var modalName: String = ""
    @Published var modalColor: Color
    @Published var modalIconName: String = "ellipsis.circle.fill"
    @Published var isLoading: Bool = false
    @Published var errorMessage: String? = nil
    @Published var showError: Bool = false

    private let categoryService: CategoryServiceProtocol
    private let currentUserId: String

    private static let colorPalette = [
        "FF6B6B", "4ECDC4", "45B7D1", "96CEB4", "DDA0DD", "F7DC6F",
        "BB8FCE", "85929E", "F39C12", "2ECC71", "3498DB", "E74C3C"
    ]

    var isEditing: Bool {
        editingCategory != nil
    }

    var canSave: Bool {
        !modalName.trimmingCharacters(in: .whitespaces).isEmpty
    }

    init(
        currentUserId: String,
        categoryService: CategoryServiceProtocol = SupabaseCategoryService()
    ) {
        self.currentUserId = currentUserId
        self.categoryService = categoryService
        self.modalColor = Color(hex: Self.colorPalette.randomElement() ?? "85929E")
    }

    func fetchCategories() async {
        guard !currentUserId.isEmpty else { return }

        isLoading = true
        defer { isLoading = false }

        do {
            categories = try await categoryService.fetchCategories(for: currentUserId)
        } catch {
            errorMessage = error.localizedDescription
            showError = true
        }
    }

    func startAdding() {
        editingCategory = nil
        modalName = ""
        modalIconName = "ellipsis.circle.fill"
        modalColor = Color(hex: Self.colorPalette.randomElement() ?? "85929E")
        showModal = true
    }

    func startEditing(_ category: Category) {
        editingCategory = category
        modalName = category.displayName
        modalIconName = category.iconName
        modalColor = category.color
        showModal = true
    }

    func cancelModal() {
        showModal = false
        editingCategory = nil
    }

    func save() async {
        let colorHex = modalColor.toHex()

        do {
            if let editing = editingCategory {
                let request = UpdateCategoryRequest(
                    display_name: modalName,
                    icon_name: modalIconName,
                    color_hex: colorHex
                )
                try await categoryService.updateCategory(id: editing.id.uuidString, request)
                if let index = categories.firstIndex(where: { $0.id == editing.id }) {
                    categories[index].displayName = modalName
                    categories[index].iconName = modalIconName
                    categories[index].colorHex = colorHex
                }
            } else {
                let request = CreateCategoryRequest(
                    user_id: currentUserId,
                    display_name: modalName,
                    icon_name: modalIconName,
                    color_hex: colorHex,
                    sort_order: categories.count
                )
                let newCategory = try await categoryService.createCategory(request)
                categories.append(newCategory)
            }
            showModal = false
            editingCategory = nil
        } catch {
            errorMessage = error.localizedDescription
            showError = true
        }
    }

    func delete(_ category: Category) async {
        do {
            try await categoryService.deleteCategory(id: category.id.uuidString)
            categories.removeAll { $0.id == category.id }
        } catch {
            errorMessage = error.localizedDescription
            showError = true
        }
    }
}
