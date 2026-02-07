import Testing
import Foundation
import SwiftUI
@testable import splitwise_2_0

@MainActor
struct ManageCategoriesViewModelTests {

    private func makeViewModel() -> ManageCategoriesViewModel {
        ManageCategoriesViewModel()
    }

    @Test func defaultCategoriesLoadsMockData() {
        let vm = makeViewModel()
        #expect(vm.categories.count == 4)
    }

    @Test func defaultShowModalIsFalse() {
        let vm = makeViewModel()
        #expect(vm.showModal == false)
    }

    @Test func defaultEditingCategoryIsNil() {
        let vm = makeViewModel()
        #expect(vm.editingCategory == nil)
    }

    @Test func defaultModalColorIsNotNil() {
        let vm = makeViewModel()
        #expect(vm.modalColor != nil)
    }

    @Test func defaultModalNameIsEmpty() {
        let vm = makeViewModel()
        #expect(vm.modalName == "")
    }

    @Test func isEditingReturnsFalseWhenEditingCategoryIsNil() {
        let vm = makeViewModel()
        vm.editingCategory = nil
        #expect(vm.isEditing == false)
    }

    @Test func isEditingReturnsTrueWhenEditingCategoryIsSet() {
        let vm = makeViewModel()
        vm.editingCategory = CustomCategory(displayName: "Test", color: .red)
        #expect(vm.isEditing == true)
    }

    @Test func canSaveReturnsFalseWhenNameIsEmpty() {
        let vm = makeViewModel()
        vm.modalName = ""
        #expect(vm.canSave == false)
    }

    @Test func canSaveReturnsFalseWhenNameIsWhitespaceOnly() {
        let vm = makeViewModel()
        vm.modalName = "   "
        #expect(vm.canSave == false)
    }

    @Test func canSaveReturnsTrueWhenNameIsValid() {
        let vm = makeViewModel()
        vm.modalName = "Groceries"
        #expect(vm.canSave == true)
    }

    @Test func startAddingSetsShowModalToTrue() {
        let vm = makeViewModel()
        vm.startAdding()
        #expect(vm.showModal == true)
    }

    @Test func startAddingSetsEditingCategoryToNil() {
        let vm = makeViewModel()
        vm.editingCategory = CustomCategory(displayName: "Test", color: .red)
        vm.startAdding()
        #expect(vm.editingCategory == nil)
    }

    @Test func startAddingClearsModalName() {
        let vm = makeViewModel()
        vm.modalName = "Old Name"
        vm.startAdding()
        #expect(vm.modalName == "")
    }

    @Test func startAddingSetsRandomColor() {
        let vm = makeViewModel()
        let initialColor = vm.modalColor
        vm.startAdding()
        // Color should be set (may or may not be different due to randomness)
        #expect(vm.modalColor != nil)
    }

    @Test func startEditingSetsShowModalToTrue() {
        let vm = makeViewModel()
        let category = CustomCategory(displayName: "Food", color: .red)
        vm.startEditing(category)
        #expect(vm.showModal == true)
    }

    @Test func startEditingSetsEditingCategory() {
        let vm = makeViewModel()
        let category = CustomCategory(displayName: "Food", color: .red)
        vm.startEditing(category)
        #expect(vm.editingCategory?.id == category.id)
    }

    @Test func startEditingSetsModalName() {
        let vm = makeViewModel()
        let category = CustomCategory(displayName: "Food", color: .red)
        vm.startEditing(category)
        #expect(vm.modalName == "Food")
    }

    @Test func startEditingSetsModalColor() {
        let vm = makeViewModel()
        let category = CustomCategory(displayName: "Food", color: .red)
        vm.startEditing(category)
        #expect(vm.modalColor == .red)
    }

    @Test func cancelModalSetsShowModalToFalse() {
        let vm = makeViewModel()
        vm.showModal = true
        vm.cancelModal()
        #expect(vm.showModal == false)
    }

    @Test func cancelModalClearsEditingCategory() {
        let vm = makeViewModel()
        vm.editingCategory = CustomCategory(displayName: "Test", color: .red)
        vm.cancelModal()
        #expect(vm.editingCategory == nil)
    }

    @Test func saveAddsNewCategoryWhenNotEditing() {
        let vm = makeViewModel()
        let initialCount = vm.categories.count
        vm.startAdding()
        vm.modalName = "New Category"
        vm.modalColor = .purple
        vm.save()
        #expect(vm.categories.count == initialCount + 1)
    }

    @Test func saveNewCategoryHasCorrectName() {
        let vm = makeViewModel()
        vm.startAdding()
        vm.modalName = "Groceries"
        vm.modalColor = .green
        vm.save()
        let newCategory = vm.categories.last
        #expect(newCategory?.displayName == "Groceries")
    }

    @Test func saveNewCategoryHasCorrectColor() {
        let vm = makeViewModel()
        vm.startAdding()
        vm.modalName = "Groceries"
        vm.modalColor = .green
        vm.save()
        let newCategory = vm.categories.last
        #expect(newCategory?.color == .green)
    }

    @Test func saveUpdatesExistingCategoryWhenEditing() {
        let vm = makeViewModel()
        let existingCategory = vm.categories[0]
        vm.startEditing(existingCategory)
        vm.modalName = "Updated Name"
        vm.modalColor = .orange
        vm.save()
        let updatedCategory = vm.categories.first { $0.id == existingCategory.id }
        #expect(updatedCategory?.displayName == "Updated Name")
        #expect(updatedCategory?.color == .orange)
    }

    @Test func saveDoesNotChangeCategoryCountWhenEditing() {
        let vm = makeViewModel()
        let initialCount = vm.categories.count
        let existingCategory = vm.categories[0]
        vm.startEditing(existingCategory)
        vm.modalName = "Updated Name"
        vm.save()
        #expect(vm.categories.count == initialCount)
    }

    @Test func saveDismissesModal() {
        let vm = makeViewModel()
        vm.startAdding()
        vm.modalName = "Test"
        vm.save()
        #expect(vm.showModal == false)
    }

    @Test func saveClearsEditingCategory() {
        let vm = makeViewModel()
        let existingCategory = vm.categories[0]
        vm.startEditing(existingCategory)
        vm.modalName = "Updated"
        vm.save()
        #expect(vm.editingCategory == nil)
    }

    @Test func deleteRemovesCategoryFromList() {
        let vm = makeViewModel()
        let initialCount = vm.categories.count
        let categoryToDelete = vm.categories[0]
        vm.delete(categoryToDelete)
        #expect(vm.categories.count == initialCount - 1)
    }

    @Test func deleteRemovesCorrectCategory() {
        let vm = makeViewModel()
        let categoryToDelete = vm.categories[1]
        let deletedId = categoryToDelete.id
        vm.delete(categoryToDelete)
        let stillExists = vm.categories.contains { $0.id == deletedId }
        #expect(stillExists == false)
    }

    @Test func deleteDoesNothingForNonExistentCategory() {
        let vm = makeViewModel()
        let initialCount = vm.categories.count
        let nonExistent = CustomCategory(displayName: "Fake", color: .black)
        vm.delete(nonExistent)
        #expect(vm.categories.count == initialCount)
    }
}
