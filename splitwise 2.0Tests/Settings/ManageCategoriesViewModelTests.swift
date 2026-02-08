import Testing
import Foundation
import SwiftUI
@testable import splitwise_2_0

@MainActor
struct ManageCategoriesViewModelTests {

    static let testUserId = "bd1263be-28b5-4639-8e04-7c25b6abfc51"

    static let testCategoryFood = Category(
        id: UUID(uuidString: "a1b2c3d4-e5f6-7890-abcd-ef1234567890")!,
        displayName: "Food & Dining",
        iconName: "fork.knife",
        colorHex: "FF6B6B",
        sortOrder: 0,
        isDefault: true
    )

    static let testCategoryTransport = Category(
        id: UUID(uuidString: "b2c3d4e5-f6a7-8901-bcde-f12345678901")!,
        displayName: "Transportation",
        iconName: "car.fill",
        colorHex: "4ECDC4",
        sortOrder: 1,
        isDefault: true
    )

    private func makeViewModel(
        categoryService: MockCategoryService = MockCategoryService()
    ) -> ManageCategoriesViewModel {
        ManageCategoriesViewModel(
            currentUserId: Self.testUserId,
            categoryService: categoryService
        )
    }

    @Test func defaultCategoriesIsEmpty() {
        let vm = makeViewModel()
        #expect(vm.categories.isEmpty)
    }

    @Test func defaultShowModalIsFalse() {
        let vm = makeViewModel()
        #expect(vm.showModal == false)
    }

    @Test func defaultEditingCategoryIsNil() {
        let vm = makeViewModel()
        #expect(vm.editingCategory == nil)
    }

    @Test func defaultIsLoadingIsFalse() {
        let vm = makeViewModel()
        #expect(vm.isLoading == false)
    }

    @Test func defaultErrorMessageIsNil() {
        let vm = makeViewModel()
        #expect(vm.errorMessage == nil)
    }

    @Test func defaultShowErrorIsFalse() {
        let vm = makeViewModel()
        #expect(vm.showError == false)
    }

    @Test func defaultModalNameIsEmpty() {
        let vm = makeViewModel()
        #expect(vm.modalName == "")
    }

    @Test func defaultModalIconNameIsDefault() {
        let vm = makeViewModel()
        #expect(vm.modalIconName == "ellipsis.circle.fill")
    }

    @Test func isEditingReturnsFalseWhenEditingCategoryIsNil() {
        let vm = makeViewModel()
        vm.editingCategory = nil
        #expect(vm.isEditing == false)
    }

    @Test func isEditingReturnsTrueWhenEditingCategoryIsSet() {
        let vm = makeViewModel()
        vm.editingCategory = Self.testCategoryFood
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

    @Test func fetchCategoriesSetsCategories() async {
        let mock = MockCategoryService()
        mock.categoriesToReturn = [Self.testCategoryFood, Self.testCategoryTransport]
        let vm = makeViewModel(categoryService: mock)
        await vm.fetchCategories()
        #expect(vm.categories.count == 2)
        #expect(vm.categories[0].displayName == "Food & Dining")
    }

    @Test func fetchCategoriesPassesUserId() async {
        let mock = MockCategoryService()
        let vm = makeViewModel(categoryService: mock)
        await vm.fetchCategories()
        #expect(mock.lastFetchCategoriesUserId == Self.testUserId)
    }

    @Test func fetchCategoriesSetsErrorOnFailure() async {
        let mock = MockCategoryService()
        mock.shouldThrow = true
        let vm = makeViewModel(categoryService: mock)
        await vm.fetchCategories()
        #expect(vm.errorMessage != nil)
        #expect(vm.showError == true)
    }

    @Test func fetchCategoriesIsLoadingFalseAfterCompletion() async {
        let mock = MockCategoryService()
        let vm = makeViewModel(categoryService: mock)
        await vm.fetchCategories()
        #expect(vm.isLoading == false)
    }

    @Test func startAddingSetsShowModalToTrue() {
        let vm = makeViewModel()
        vm.startAdding()
        #expect(vm.showModal == true)
    }

    @Test func startAddingSetsEditingCategoryToNil() {
        let vm = makeViewModel()
        vm.editingCategory = Self.testCategoryFood
        vm.startAdding()
        #expect(vm.editingCategory == nil)
    }

    @Test func startAddingClearsModalName() {
        let vm = makeViewModel()
        vm.modalName = "Old Name"
        vm.startAdding()
        #expect(vm.modalName == "")
    }

    @Test func startAddingSetsDefaultIconName() {
        let vm = makeViewModel()
        vm.startAdding()
        #expect(vm.modalIconName == "ellipsis.circle.fill")
    }

    @Test func startEditingSetsShowModalToTrue() {
        let vm = makeViewModel()
        vm.startEditing(Self.testCategoryFood)
        #expect(vm.showModal == true)
    }

    @Test func startEditingSetsEditingCategory() {
        let vm = makeViewModel()
        vm.startEditing(Self.testCategoryFood)
        #expect(vm.editingCategory?.id == Self.testCategoryFood.id)
    }

    @Test func startEditingSetsModalName() {
        let vm = makeViewModel()
        vm.startEditing(Self.testCategoryFood)
        #expect(vm.modalName == "Food & Dining")
    }

    @Test func startEditingSetsModalIconName() {
        let vm = makeViewModel()
        vm.startEditing(Self.testCategoryFood)
        #expect(vm.modalIconName == "fork.knife")
    }

    @Test func cancelModalSetsShowModalToFalse() {
        let vm = makeViewModel()
        vm.showModal = true
        vm.cancelModal()
        #expect(vm.showModal == false)
    }

    @Test func cancelModalClearsEditingCategory() {
        let vm = makeViewModel()
        vm.editingCategory = Self.testCategoryFood
        vm.cancelModal()
        #expect(vm.editingCategory == nil)
    }

    @Test func saveCreatesNewCategoryWhenNotEditing() async {
        let mock = MockCategoryService()
        let vm = makeViewModel(categoryService: mock)
        vm.startAdding()
        vm.modalName = "New Category"
        vm.modalColor = Color(hex: "FF6B6B")
        vm.modalIconName = "star.fill"
        await vm.save()
        #expect(mock.createCategoryCallCount == 1)
        #expect(mock.lastCreatedRequest?.display_name == "New Category")
        #expect(mock.lastCreatedRequest?.icon_name == "star.fill")
        #expect(mock.lastCreatedRequest?.user_id == Self.testUserId)
    }

    @Test func saveAppendsNewCategoryToList() async {
        let mock = MockCategoryService()
        let vm = makeViewModel(categoryService: mock)
        vm.startAdding()
        vm.modalName = "New Category"
        vm.modalColor = Color(hex: "FF6B6B")
        vm.modalIconName = "star.fill"
        await vm.save()
        #expect(vm.categories.count == 1)
        #expect(vm.categories.last?.displayName == "New Category")
    }

    @Test func saveUpdatesExistingCategoryWhenEditing() async {
        let mock = MockCategoryService()
        mock.categoriesToReturn = [Self.testCategoryFood]
        let vm = makeViewModel(categoryService: mock)
        await vm.fetchCategories()
        vm.startEditing(vm.categories[0])
        vm.modalName = "Updated Name"
        vm.modalIconName = "heart.fill"
        await vm.save()
        #expect(mock.updateCategoryCallCount == 1)
        #expect(mock.lastUpdatedCategoryId == Self.testCategoryFood.id.uuidString)
    }

    @Test func saveUpdatesLocalCategoryWhenEditing() async {
        let mock = MockCategoryService()
        mock.categoriesToReturn = [Self.testCategoryFood]
        let vm = makeViewModel(categoryService: mock)
        await vm.fetchCategories()
        vm.startEditing(vm.categories[0])
        vm.modalName = "Updated Name"
        await vm.save()
        #expect(vm.categories[0].displayName == "Updated Name")
    }

    @Test func saveDoesNotChangeCategoryCountWhenEditing() async {
        let mock = MockCategoryService()
        mock.categoriesToReturn = [Self.testCategoryFood, Self.testCategoryTransport]
        let vm = makeViewModel(categoryService: mock)
        await vm.fetchCategories()
        vm.startEditing(vm.categories[0])
        vm.modalName = "Updated Name"
        await vm.save()
        #expect(vm.categories.count == 2)
    }

    @Test func saveDismissesModal() async {
        let mock = MockCategoryService()
        let vm = makeViewModel(categoryService: mock)
        vm.startAdding()
        vm.modalName = "Test"
        await vm.save()
        #expect(vm.showModal == false)
    }

    @Test func saveSetsErrorOnFailure() async {
        let mock = MockCategoryService()
        mock.shouldThrow = true
        let vm = makeViewModel(categoryService: mock)
        vm.startAdding()
        vm.modalName = "Test"
        await vm.save()
        #expect(vm.errorMessage != nil)
        #expect(vm.showError == true)
    }

    @Test func deleteCallsDeleteCategory() async {
        let mock = MockCategoryService()
        mock.categoriesToReturn = [Self.testCategoryFood]
        let vm = makeViewModel(categoryService: mock)
        await vm.fetchCategories()
        await vm.delete(vm.categories[0])
        #expect(mock.deleteCategoryCallCount == 1)
        #expect(mock.lastDeletedCategoryId == Self.testCategoryFood.id.uuidString)
    }

    @Test func deleteRemovesCategoryFromList() async {
        let mock = MockCategoryService()
        mock.categoriesToReturn = [Self.testCategoryFood, Self.testCategoryTransport]
        let vm = makeViewModel(categoryService: mock)
        await vm.fetchCategories()
        await vm.delete(vm.categories[0])
        #expect(vm.categories.count == 1)
        #expect(vm.categories[0].id == Self.testCategoryTransport.id)
    }

    @Test func deleteSetsErrorOnFailure() async {
        let mock = MockCategoryService()
        mock.shouldThrow = true
        mock.categoriesToReturn = [Self.testCategoryFood]
        let vm = makeViewModel(categoryService: mock)
        // Fetch first with shouldThrow = false
        mock.shouldThrow = false
        await vm.fetchCategories()
        mock.shouldThrow = true
        await vm.delete(vm.categories[0])
        #expect(vm.errorMessage != nil)
        #expect(vm.showError == true)
    }
}
