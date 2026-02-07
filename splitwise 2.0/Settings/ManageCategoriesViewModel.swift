import SwiftUI
import Combine

@MainActor
class ManageCategoriesViewModel: ObservableObject {
    @Published var categories: [CustomCategory]
    @Published var showModal: Bool = false
    @Published var editingCategory: CustomCategory?
    @Published var modalName: String = ""
    @Published var modalColor: Color

    var isEditing: Bool {
        editingCategory != nil
    }

    var canSave: Bool {
        !modalName.trimmingCharacters(in: .whitespaces).isEmpty
    }

    init() {
        self.categories = CustomCategory.mockCategories
        self.modalColor = CustomCategory.randomColor()
    }

    func startAdding() {
        editingCategory = nil
        modalName = ""
        modalColor = CustomCategory.randomColor()
        showModal = true
    }

    func startEditing(_ category: CustomCategory) {
        editingCategory = category
        modalName = category.displayName
        modalColor = category.color
        showModal = true
    }

    func cancelModal() {
        showModal = false
        editingCategory = nil
    }

    func save() {
        if let editing = editingCategory {
            if let index = categories.firstIndex(where: { $0.id == editing.id }) {
                categories[index].displayName = modalName
                categories[index].color = modalColor
            }
        } else {
            let newCategory = CustomCategory(
                displayName: modalName,
                color: modalColor
            )
            categories.append(newCategory)
        }
        showModal = false
        editingCategory = nil
    }

    func delete(_ category: CustomCategory) {
        categories.removeAll { $0.id == category.id }
    }
}
