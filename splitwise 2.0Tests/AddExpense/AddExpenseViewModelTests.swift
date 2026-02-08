import Testing
import Foundation
import SwiftUI
@testable import splitwise_2_0

@MainActor
struct AddExpenseViewModelTests {

    private static let testGroupId = UUID(uuidString: "660e8400-e29b-41d4-a716-446655440000")!
    private static let testUserId = UUID(uuidString: "770e8400-e29b-41d4-a716-446655440000")!
    private static let testUserId2 = UUID(uuidString: "880e8400-e29b-41d4-a716-446655440000")!
    private static let testUserId3 = UUID(uuidString: "990e8400-e29b-41d4-a716-446655440000")!
    private static let testCurrentUserId = "b2c3d4e5-f6a7-8901-bcde-f12345678901"

    private static let testCategoryFood = Category(
        id: UUID(uuidString: "c1c1c1c1-0000-0000-0000-000000000001")!,
        displayName: "Food & Dining",
        iconName: "fork.knife",
        colorHex: "FF6B6B",
        sortOrder: 0,
        isDefault: true
    )

    private static let testCategoryEntertainment = Category(
        id: UUID(uuidString: "c1c1c1c1-0000-0000-0000-000000000002")!,
        displayName: "Entertainment",
        iconName: "film.fill",
        colorHex: "96CEB4",
        sortOrder: 3,
        isDefault: true
    )

    private static let testCategoryTransportation = Category(
        id: UUID(uuidString: "c1c1c1c1-0000-0000-0000-000000000003")!,
        displayName: "Transportation",
        iconName: "car.fill",
        colorHex: "4ECDC4",
        sortOrder: 1,
        isDefault: true
    )

    private static var testGroup: GroupResponse {
        GroupResponse(id: testGroupId, name: "Roommates", description: nil)
    }

    private static var testMembers: [GroupMemberResponse] {
        [
            GroupMemberResponse(
                user_id: testUserId,
                profiles: ProfileResponse(id: testUserId, display_name: "Alice")
            ),
            GroupMemberResponse(
                user_id: testUserId2,
                profiles: ProfileResponse(id: testUserId2, display_name: "Bob")
            ),
            GroupMemberResponse(
                user_id: testUserId3,
                profiles: ProfileResponse(id: testUserId3, display_name: "Charlie")
            ),
        ]
    }

    private func makeViewModel(
        currentUserId: String = testCurrentUserId,
        expenseService: ExpenseServiceProtocol = MockExpenseService(),
        groupService: GroupServiceProtocol = MockGroupService(),
        categoryService: CategoryServiceProtocol = MockCategoryService(),
        editingExpense: Expense? = nil
    ) -> AddExpenseViewModel {
        AddExpenseViewModel(
            currentUserId: currentUserId,
            expenseService: expenseService,
            groupService: groupService,
            categoryService: categoryService,
            editingExpense: editingExpense
        )
    }

    @Test func defaultExpenseItemsHasOneItem() {
        let vm = makeViewModel()
        #expect(vm.expenseItems.count == 1)
    }

    @Test func defaultFirstItemAmountIsEmpty() {
        let vm = makeViewModel()
        #expect(vm.expenseItems[0].amount == "")
    }

    @Test func defaultFirstItemCategoryIsNil() {
        let vm = makeViewModel()
        #expect(vm.expenseItems[0].selectedCategory == nil)
    }

    @Test func defaultFirstItemNoteIsEmpty() {
        let vm = makeViewModel()
        #expect(vm.expenseItems[0].note == "")
    }

    @Test func defaultGroupIsNil() {
        let vm = makeViewModel()
        #expect(vm.selectedGroup == nil)
    }

    @Test func defaultFirstItemSplitMethodIsEqual() {
        let vm = makeViewModel()
        #expect(vm.expenseItems[0].splitMethod == .equal)
    }

    @Test func defaultPickersAreClosed() {
        let vm = makeViewModel()
        #expect(vm.showCategoryPicker == false)
        #expect(vm.showGroupPicker == false)
    }

    @Test func defaultFirstItemShowSplitDetailsIsFalse() {
        let vm = makeViewModel()
        #expect(vm.expenseItems[0].showSplitDetails == false)
    }

    @Test func defaultFirstItemPercentageSplitsIsEmpty() {
        let vm = makeViewModel()
        #expect(vm.expenseItems[0].percentageSplits.isEmpty)
    }

    @Test func defaultFirstItemExactSplitsIsEmpty() {
        let vm = makeViewModel()
        #expect(vm.expenseItems[0].exactSplits.isEmpty)
    }

    @Test func defaultGroupsIsEmpty() {
        let vm = makeViewModel()
        #expect(vm.groups.isEmpty)
    }

    @Test func defaultMembersIsEmpty() {
        let vm = makeViewModel()
        #expect(vm.members.isEmpty)
    }

    @Test func defaultIsLoadingGroupsIsFalse() {
        let vm = makeViewModel()
        #expect(vm.isLoadingGroups == false)
    }

    @Test func defaultIsLoadingMembersIsFalse() {
        let vm = makeViewModel()
        #expect(vm.isLoadingMembers == false)
    }

    @Test func defaultCategoryPickerTargetItemIdIsNil() {
        let vm = makeViewModel()
        #expect(vm.categoryPickerTargetItemId == nil)
    }

    @Test func defaultSplitPickerTargetItemIdIsNil() {
        let vm = makeViewModel()
        #expect(vm.splitPickerTargetItemId == nil)
    }

    @Test func defaultCategoriesIsEmpty() {
        let vm = makeViewModel()
        #expect(vm.categories.isEmpty)
    }

    @Test func defaultIsLoadingCategoriesIsFalse() {
        let vm = makeViewModel()
        #expect(vm.isLoadingCategories == false)
    }

    @Test func addExpenseItemIncreasesCount() {
        let vm = makeViewModel()
        vm.addExpenseItem()
        #expect(vm.expenseItems.count == 2)
    }

    @Test func addExpenseItemCreatesNewItemWithDefaults() {
        let vm = makeViewModel()
        vm.addExpenseItem()
        let newItem = vm.expenseItems[1]
        #expect(newItem.amount == "")
        #expect(newItem.selectedCategory == nil)
        #expect(newItem.note == "")
    }

    @Test func addExpenseItemCreatesUniqueIds() {
        let vm = makeViewModel()
        vm.addExpenseItem()
        #expect(vm.expenseItems[0].id != vm.expenseItems[1].id)
    }

    @Test func removeExpenseItemDecreasesCount() {
        let vm = makeViewModel()
        vm.addExpenseItem()
        let idToRemove = vm.expenseItems[1].id
        vm.removeExpenseItem(id: idToRemove)
        #expect(vm.expenseItems.count == 1)
    }

    @Test func removeExpenseItemRemovesCorrectItem() {
        let vm = makeViewModel()
        let firstId = vm.expenseItems[0].id
        vm.addExpenseItem()
        let secondId = vm.expenseItems[1].id
        vm.removeExpenseItem(id: firstId)
        #expect(vm.expenseItems.count == 1)
        #expect(vm.expenseItems[0].id == secondId)
    }

    @Test func removeExpenseItemDoesNothingWhenOnlyOneItem() {
        let vm = makeViewModel()
        let onlyId = vm.expenseItems[0].id
        vm.removeExpenseItem(id: onlyId)
        #expect(vm.expenseItems.count == 1)
    }

    @Test func canRemoveItemIsFalseWithOneItem() {
        let vm = makeViewModel()
        #expect(vm.canRemoveItem == false)
    }

    @Test func canRemoveItemIsTrueWithMultipleItems() {
        let vm = makeViewModel()
        vm.addExpenseItem()
        #expect(vm.canRemoveItem == true)
    }

    @Test func isValidReturnsFalseWhenAllItemsAmountEmpty() {
        let vm = makeViewModel()
        vm.expenseItems[0].amount = ""
        #expect(vm.isValid == false)
    }

    @Test func isValidReturnsFalseWhenAmountIsZero() {
        let vm = makeViewModel()
        vm.expenseItems[0].amount = "0"
        #expect(vm.isValid == false)
    }

    @Test func isValidReturnsFalseWhenAmountIsNonNumeric() {
        let vm = makeViewModel()
        vm.expenseItems[0].amount = "abc"
        #expect(vm.isValid == false)
    }

    @Test func isValidReturnsTrueWhenSingleItemValid() {
        let vm = makeViewModel()
        vm.expenseItems[0].amount = "25.50"
        #expect(vm.isValid == true)
    }

    @Test func isValidReturnsFalseWhenAnyItemInvalid() {
        let vm = makeViewModel()
        vm.expenseItems[0].amount = "25.50"
        vm.addExpenseItem()
        vm.expenseItems[1].amount = ""
        #expect(vm.isValid == false)
    }

    @Test func isValidReturnsTrueWhenAllItemsValid() {
        let vm = makeViewModel()
        vm.expenseItems[0].amount = "25.50"
        vm.addExpenseItem()
        vm.expenseItems[1].amount = "10.00"
        #expect(vm.isValid == true)
    }

    @Test func isGroupExpenseReturnsFalseWhenNoGroup() {
        let vm = makeViewModel()
        vm.selectedGroup = nil
        #expect(vm.isGroupExpense == false)
    }

    @Test func isGroupExpenseReturnsTrueWhenGroupSet() {
        let vm = makeViewModel()
        vm.selectedGroup = Self.testGroup
        #expect(vm.isGroupExpense == true)
    }

    @Test func groupDisplayNameReturnsNoneWhenNoGroup() {
        let vm = makeViewModel()
        vm.selectedGroup = nil
        #expect(vm.groupDisplayName == "None")
    }

    @Test func groupDisplayNameReturnsGroupName() {
        let vm = makeViewModel()
        vm.selectedGroup = Self.testGroup
        #expect(vm.groupDisplayName == "Roommates")
    }

    @Test func groupMembersEmptyWhenNoGroup() {
        let vm = makeViewModel()
        vm.selectedGroup = nil
        #expect(vm.groupMembers.isEmpty)
    }

    @Test func groupMembersIncludesYouAndMemberDisplayNames() {
        let vm = makeViewModel()
        vm.selectedGroup = Self.testGroup
        vm.members = Self.testMembers
        let members = vm.groupMembers
        #expect(members.first == "You")
        #expect(members.contains("Alice"))
        #expect(members.contains("Bob"))
        #expect(members.contains("Charlie"))
        #expect(members.count == 4)
    }

    @Test func groupMembersExcludesCurrentUserFromMemberList() {
        let vm = makeViewModel()
        vm.selectedGroup = Self.testGroup
        let currentUserId = UUID(uuidString: Self.testCurrentUserId)!
        vm.members = [
            GroupMemberResponse(
                user_id: currentUserId,
                profiles: ProfileResponse(id: currentUserId, display_name: "Me")
            ),
            GroupMemberResponse(
                user_id: Self.testUserId,
                profiles: ProfileResponse(id: Self.testUserId, display_name: "Alice")
            ),
        ]
        let members = vm.groupMembers
        #expect(members == ["You", "Alice"])
    }

    @Test func initializeSplitsPopulatesSplitsForItem() {
        let vm = makeViewModel()
        vm.selectedGroup = Self.testGroup
        vm.members = Self.testMembers
        let itemId = vm.expenseItems[0].id
        vm.initializeSplits(for: itemId)
        let memberIds = Self.testMembers.map { $0.user_id.uuidString }
        #expect(vm.expenseItems[0].percentageSplits.count == memberIds.count)
        #expect(vm.expenseItems[0].exactSplits.count == memberIds.count)
        for memberId in memberIds {
            #expect(vm.expenseItems[0].percentageSplits[memberId] != nil)
            #expect(vm.expenseItems[0].exactSplits[memberId] != nil)
        }
    }

    @Test func initializeSplitsClearsWhenNoGroup() {
        let vm = makeViewModel()
        vm.selectedGroup = Self.testGroup
        vm.members = Self.testMembers
        let itemId = vm.expenseItems[0].id
        vm.initializeSplits(for: itemId)
        vm.selectedGroup = nil
        vm.members = []
        vm.initializeSplits(for: itemId)
        #expect(vm.expenseItems[0].percentageSplits.isEmpty)
        #expect(vm.expenseItems[0].exactSplits.isEmpty)
    }

    @Test func initializeSplitsForAllItemsPopulatesAllItems() {
        let vm = makeViewModel()
        vm.addExpenseItem()
        vm.selectedGroup = Self.testGroup
        vm.members = Self.testMembers
        vm.initializeSplitsForAllItems()
        let memberIds = Self.testMembers.map { $0.user_id.uuidString }
        for item in vm.expenseItems {
            #expect(item.percentageSplits.count == memberIds.count)
            #expect(item.exactSplits.count == memberIds.count)
        }
    }

    @Test func defaultIsSavingIsFalse() {
        let vm = makeViewModel()
        #expect(vm.isSaving == false)
    }

    @Test func defaultErrorMessageIsNil() {
        let vm = makeViewModel()
        #expect(vm.errorMessage == nil)
    }

    @Test func defaultShowErrorIsFalse() {
        let vm = makeViewModel()
        #expect(vm.showError == false)
    }

    @Test func defaultDidSaveIsFalse() {
        let vm = makeViewModel()
        #expect(vm.didSave == false)
    }

    @Test func currentUserIdIsInjected() {
        let customUserId = "custom-user-id-12345"
        let vm = makeViewModel(currentUserId: customUserId)
        #expect(vm.currentUserId == customUserId)
    }

    @Test func saveSinglePersonalExpenseUsesSingleRPC() async {
        let mock = MockExpenseService()
        let vm = makeViewModel(expenseService: mock)
        vm.expenseItems[0].amount = "25.50"
        vm.expenseItems[0].selectedCategory = Self.testCategoryFood
        vm.selectedGroup = nil

        await vm.saveExpense()

        #expect(mock.addPersonalExpenseCallCount == 1)
        #expect(mock.addPersonalExpensesBatchCallCount == 0)
        #expect(mock.lastPersonalExpenseRequest?.p_user_id == Self.testCurrentUserId)
        #expect(mock.lastPersonalExpenseRequest?.p_amount == 25.50)
        #expect(mock.lastPersonalExpenseRequest?.p_category == "Food & Dining")
        #expect(mock.lastPersonalExpenseRequest?.p_currency == "USD")
        #expect(mock.lastPersonalExpenseRequest?.p_category_id == Self.testCategoryFood.id.uuidString)
    }

    @Test func saveSinglePersonalExpenseWithNilCategorySendsNilCategoryId() async {
        let mock = MockExpenseService()
        let vm = makeViewModel(expenseService: mock)
        vm.expenseItems[0].amount = "25.50"
        vm.selectedGroup = nil

        await vm.saveExpense()

        #expect(mock.lastPersonalExpenseRequest?.p_category_id == nil)
        #expect(mock.lastPersonalExpenseRequest?.p_category == "")
    }

    @Test func saveSingleGroupExpenseUsesSingleRPC() async {
        let mock = MockExpenseService()
        let vm = makeViewModel(expenseService: mock)
        vm.expenseItems[0].amount = "60.00"
        vm.expenseItems[0].selectedCategory = Self.testCategoryEntertainment
        vm.selectedGroup = Self.testGroup
        vm.members = Self.testMembers
        vm.expenseItems[0].splitMethod = .equal

        await vm.saveExpense()

        #expect(mock.addExpenseWithSplitCallCount == 1)
        #expect(mock.addExpensesWithSplitBatchCallCount == 0)
        #expect(mock.lastSplitExpenseRequest?.p_split_type == "equal")
        #expect(mock.lastSplitExpenseRequest?.p_user_id == Self.testCurrentUserId)
        #expect(mock.lastSplitExpenseRequest?.p_amount == 60.0)
        #expect(mock.lastSplitExpenseRequest?.p_group_id == Self.testGroupId.uuidString)
        #expect(mock.lastSplitExpenseRequest?.p_category == "Entertainment")
    }

    @Test func saveSingleGroupExpenseWithNilCategorySendsEmptyCategory() async {
        let mock = MockExpenseService()
        let vm = makeViewModel(expenseService: mock)
        vm.expenseItems[0].amount = "60.00"
        vm.selectedGroup = Self.testGroup
        vm.members = Self.testMembers
        vm.expenseItems[0].splitMethod = .equal

        await vm.saveExpense()

        #expect(mock.lastSplitExpenseRequest?.p_category == "")
    }

    @Test func saveMultiplePersonalExpensesUsesBatchRPC() async {
        let mock = MockExpenseService()
        let vm = makeViewModel(expenseService: mock)
        vm.expenseItems[0].amount = "25.50"
        vm.expenseItems[0].selectedCategory = Self.testCategoryFood
        vm.expenseItems[0].note = "Lunch"
        vm.addExpenseItem()
        vm.expenseItems[1].amount = "10.00"
        vm.expenseItems[1].selectedCategory = Self.testCategoryTransportation
        vm.expenseItems[1].note = "Uber"
        vm.selectedGroup = nil

        await vm.saveExpense()

        #expect(mock.addPersonalExpenseCallCount == 0)
        #expect(mock.addPersonalExpensesBatchCallCount == 1)
        let request = mock.lastBatchPersonalExpenseRequest
        #expect(request?.p_user_id == Self.testCurrentUserId)
        #expect(request?.p_expenses.count == 2)
        #expect(request?.p_expenses[0].amount == 25.50)
        #expect(request?.p_expenses[0].category == "Food & Dining")
        #expect(request?.p_expenses[0].description == "Lunch")
        #expect(request?.p_expenses[0].category_id == Self.testCategoryFood.id.uuidString)
        #expect(request?.p_expenses[1].amount == 10.00)
        #expect(request?.p_expenses[1].category == "Transportation")
        #expect(request?.p_expenses[1].description == "Uber")
        #expect(request?.p_expenses[1].category_id == Self.testCategoryTransportation.id.uuidString)
    }

    @Test func saveMultipleGroupExpensesUsesBatchRPCWithPerItemSplit() async {
        let mock = MockExpenseService()
        let vm = makeViewModel(expenseService: mock)
        vm.expenseItems[0].amount = "30.00"
        vm.expenseItems[0].selectedCategory = Self.testCategoryFood
        vm.expenseItems[0].splitMethod = .equal
        vm.addExpenseItem()
        vm.expenseItems[1].amount = "15.00"
        vm.expenseItems[1].selectedCategory = Self.testCategoryEntertainment
        vm.expenseItems[1].splitMethod = .equal
        vm.selectedGroup = Self.testGroup
        vm.members = Self.testMembers

        await vm.saveExpense()

        #expect(mock.addExpenseWithSplitCallCount == 0)
        #expect(mock.addExpensesWithSplitBatchCallCount == 1)
        let request = mock.lastBatchSplitExpenseRequest
        #expect(request?.p_user_id == Self.testCurrentUserId)
        #expect(request?.p_group_id == Self.testGroupId.uuidString)
        #expect(request?.p_expenses.count == 2)
        #expect(request?.p_expenses[0].amount == 30.0)
        #expect(request?.p_expenses[0].split_type == "equal")
        #expect(request?.p_expenses[0].participants.count == 4)
        #expect(request?.p_expenses[0].category == "Food & Dining")
        #expect(request?.p_expenses[0].category_id == Self.testCategoryFood.id.uuidString)
        #expect(request?.p_expenses[1].amount == 15.0)
        #expect(request?.p_expenses[1].split_type == "equal")
        #expect(request?.p_expenses[1].participants.count == 4)
        #expect(request?.p_expenses[1].category == "Entertainment")
        #expect(request?.p_expenses[1].category_id == Self.testCategoryEntertainment.id.uuidString)
    }

    @Test func saveMultipleGroupExpensesWithDifferentSplitMethods() async {
        let mock = MockExpenseService()
        let vm = makeViewModel(expenseService: mock)
        vm.selectedGroup = Self.testGroup
        vm.members = Self.testMembers

        vm.expenseItems[0].amount = "30.00"
        vm.expenseItems[0].splitMethod = .equal
        vm.addExpenseItem()
        vm.expenseItems[1].amount = "15.00"
        vm.expenseItems[1].splitMethod = .percentage
        vm.initializeSplits(for: vm.expenseItems[1].id)
        let aliceId = Self.testUserId.uuidString
        vm.expenseItems[1].percentageSplits[aliceId] = "60"

        await vm.saveExpense()

        let request = mock.lastBatchSplitExpenseRequest
        #expect(request?.p_expenses[0].split_type == "equal")
        #expect(request?.p_expenses[1].split_type == "percentage")
        let item2Participants = request?.p_expenses[1].participants ?? []
        let aliceParticipant = item2Participants.first { $0.user_id == aliceId }
        #expect(aliceParticipant?.percentage == 60.0)
    }

    @Test func saveSingleItemPassesNoteAsDescription() async {
        let mock = MockExpenseService()
        let vm = makeViewModel(expenseService: mock)
        vm.expenseItems[0].amount = "10.00"
        vm.expenseItems[0].note = "Test note"
        vm.selectedGroup = nil

        await vm.saveExpense()

        #expect(mock.lastPersonalExpenseRequest?.p_description == "Test note")
    }

    @Test func saveExpenseSetsDidSaveOnSuccess() async {
        let mock = MockExpenseService()
        let vm = makeViewModel(expenseService: mock)
        vm.expenseItems[0].amount = "10.00"

        await vm.saveExpense()

        #expect(vm.didSave == true)
    }

    @Test func saveExpenseSetsErrorOnFailure() async {
        let mock = MockExpenseService()
        mock.shouldThrow = true
        let vm = makeViewModel(expenseService: mock)
        vm.expenseItems[0].amount = "10.00"

        await vm.saveExpense()

        #expect(vm.didSave == false)
        #expect(vm.showError == true)
        #expect(vm.errorMessage != nil)
    }

    @Test func saveExpenseSetIsSavingToFalseAfterCompletion() async {
        let mock = MockExpenseService()
        let vm = makeViewModel(expenseService: mock)
        vm.expenseItems[0].amount = "10.00"

        await vm.saveExpense()

        #expect(vm.isSaving == false)
    }

    @Test func saveExpenseSetIsSavingToFalseAfterFailure() async {
        let mock = MockExpenseService()
        mock.shouldThrow = true
        let vm = makeViewModel(expenseService: mock)
        vm.expenseItems[0].amount = "10.00"

        await vm.saveExpense()

        #expect(vm.isSaving == false)
    }

    @Test func equalSplitBuildsCorrectParticipantCount() async {
        let mock = MockExpenseService()
        let vm = makeViewModel(expenseService: mock)
        vm.expenseItems[0].amount = "100.00"
        vm.selectedGroup = Self.testGroup
        vm.members = Self.testMembers
        vm.expenseItems[0].splitMethod = .equal

        await vm.saveExpense()

        let participants = mock.lastSplitExpenseRequest?.p_participants
        #expect(participants?.count == 4)
    }

    @Test func equalSplitSendsOnlyUserIds() async {
        let mock = MockExpenseService()
        let vm = makeViewModel(expenseService: mock)
        vm.expenseItems[0].amount = "100.00"
        vm.selectedGroup = Self.testGroup
        vm.members = Self.testMembers
        vm.expenseItems[0].splitMethod = .equal

        await vm.saveExpense()

        let participants = mock.lastSplitExpenseRequest?.p_participants ?? []
        for participant in participants {
            #expect(participant.percentage == nil)
            #expect(participant.amount == nil)
        }
    }

    @Test func equalSplitUsesRealUserIds() async {
        let mock = MockExpenseService()
        let vm = makeViewModel(expenseService: mock)
        vm.expenseItems[0].amount = "100.00"
        vm.selectedGroup = Self.testGroup
        vm.members = Self.testMembers
        vm.expenseItems[0].splitMethod = .equal

        await vm.saveExpense()

        let participantIds = mock.lastSplitExpenseRequest?.p_participants.map(\.user_id) ?? []
        #expect(participantIds.contains(Self.testCurrentUserId))
        #expect(participantIds.contains(Self.testUserId.uuidString))
        #expect(participantIds.contains(Self.testUserId2.uuidString))
        #expect(participantIds.contains(Self.testUserId3.uuidString))
    }

    @Test func dateFormattingProducesCorrectFormat() async {
        let mock = MockExpenseService()
        let vm = makeViewModel(expenseService: mock)
        vm.expenseItems[0].amount = "10.00"

        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC")!
        let components = DateComponents(year: 2025, month: 3, day: 15)
        vm.date = calendar.date(from: components)!

        await vm.saveExpense()

        #expect(mock.lastPersonalExpenseRequest?.p_date == "2025-03-15")
    }

    @Test func percentageSplitUsesStoredPercentages() async {
        let mock = MockExpenseService()
        let vm = makeViewModel(expenseService: mock)
        vm.expenseItems[0].amount = "100.00"
        vm.selectedGroup = Self.testGroup
        vm.members = Self.testMembers
        vm.expenseItems[0].splitMethod = .percentage
        vm.initializeSplits(for: vm.expenseItems[0].id)
        let aliceId = Self.testUserId.uuidString
        vm.expenseItems[0].percentageSplits[aliceId] = "50"

        await vm.saveExpense()

        let participants = mock.lastSplitExpenseRequest?.p_participants ?? []
        let aliceParticipant = participants.first { $0.user_id == aliceId }
        #expect(aliceParticipant?.percentage == 50.0)
    }

    @Test func exactSplitSendsRawAmounts() async {
        let mock = MockExpenseService()
        let vm = makeViewModel(expenseService: mock)
        vm.expenseItems[0].amount = "100.00"
        vm.selectedGroup = Self.testGroup
        vm.members = Self.testMembers
        vm.expenseItems[0].splitMethod = .exact
        vm.initializeSplits(for: vm.expenseItems[0].id)
        let aliceId = Self.testUserId.uuidString
        vm.expenseItems[0].exactSplits[aliceId] = "50"

        await vm.saveExpense()

        let participants = mock.lastSplitExpenseRequest?.p_participants ?? []
        let aliceParticipant = participants.first { $0.user_id == aliceId }
        #expect(aliceParticipant?.amount == 50.0)
        #expect(aliceParticipant?.percentage == nil)
    }

    @Test func fetchGroupsSetsGroupsOnSuccess() async {
        let mockGroup = MockGroupService()
        mockGroup.groupsToReturn = [Self.testGroup]
        let vm = makeViewModel(groupService: mockGroup)

        await vm.fetchGroups()

        #expect(vm.groups.count == 1)
        #expect(vm.groups[0].name == "Roommates")
    }

    @Test func fetchGroupsSetsIsLoadingGroupsToFalseAfterSuccess() async {
        let mockGroup = MockGroupService()
        let vm = makeViewModel(groupService: mockGroup)

        await vm.fetchGroups()

        #expect(vm.isLoadingGroups == false)
    }

    @Test func fetchGroupsSetsErrorOnFailure() async {
        let mockGroup = MockGroupService()
        mockGroup.shouldThrow = true
        let vm = makeViewModel(groupService: mockGroup)

        await vm.fetchGroups()

        #expect(vm.groups.isEmpty)
        #expect(vm.showError == true)
        #expect(vm.errorMessage != nil)
    }

    @Test func fetchGroupsSetsIsLoadingGroupsToFalseAfterFailure() async {
        let mockGroup = MockGroupService()
        mockGroup.shouldThrow = true
        let vm = makeViewModel(groupService: mockGroup)

        await vm.fetchGroups()

        #expect(vm.isLoadingGroups == false)
    }

    @Test func fetchGroupsPassesCurrentUserId() async {
        let mockGroup = MockGroupService()
        let vm = makeViewModel(groupService: mockGroup)

        await vm.fetchGroups()

        #expect(mockGroup.lastFetchGroupsUserId == Self.testCurrentUserId)
    }

    @Test func fetchMembersSetsMembersOnSuccess() async {
        let mockGroup = MockGroupService()
        mockGroup.membersToReturn = Self.testMembers
        let vm = makeViewModel(groupService: mockGroup)

        await vm.fetchMembers(for: Self.testGroupId.uuidString)

        #expect(vm.members.count == 3)
    }

    @Test func fetchMembersSetsIsLoadingMembersToFalseAfterSuccess() async {
        let mockGroup = MockGroupService()
        let vm = makeViewModel(groupService: mockGroup)

        await vm.fetchMembers(for: Self.testGroupId.uuidString)

        #expect(vm.isLoadingMembers == false)
    }

    @Test func fetchMembersSetsErrorOnFailure() async {
        let mockGroup = MockGroupService()
        mockGroup.shouldThrow = true
        let vm = makeViewModel(groupService: mockGroup)

        await vm.fetchMembers(for: Self.testGroupId.uuidString)

        #expect(vm.members.isEmpty)
        #expect(vm.showError == true)
        #expect(vm.errorMessage != nil)
    }

    @Test func fetchMembersSetsIsLoadingMembersToFalseAfterFailure() async {
        let mockGroup = MockGroupService()
        mockGroup.shouldThrow = true
        let vm = makeViewModel(groupService: mockGroup)

        await vm.fetchMembers(for: Self.testGroupId.uuidString)

        #expect(vm.isLoadingMembers == false)
    }

    @Test func fetchMembersPassesGroupId() async {
        let mockGroup = MockGroupService()
        let vm = makeViewModel(groupService: mockGroup)
        let groupId = Self.testGroupId.uuidString

        await vm.fetchMembers(for: groupId)

        #expect(mockGroup.lastFetchMembersGroupId == groupId)
    }

    @Test func batchPersonalExpenseIncludesDateAndCurrency() async {
        let mock = MockExpenseService()
        let vm = makeViewModel(expenseService: mock)
        vm.expenseItems[0].amount = "10.00"
        vm.addExpenseItem()
        vm.expenseItems[1].amount = "20.00"
        vm.selectedGroup = nil

        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC")!
        let components = DateComponents(year: 2025, month: 6, day: 1)
        vm.date = calendar.date(from: components)!

        await vm.saveExpense()

        let expenses = mock.lastBatchPersonalExpenseRequest?.p_expenses ?? []
        #expect(expenses[0].date == "2025-06-01")
        #expect(expenses[0].currency == "USD")
        #expect(expenses[1].date == "2025-06-01")
        #expect(expenses[1].currency == "USD")
    }

    @Test func batchSplitExpenseIncludesSharedFields() async {
        let mock = MockExpenseService()
        let vm = makeViewModel(expenseService: mock)
        vm.expenseItems[0].amount = "30.00"
        vm.expenseItems[0].splitMethod = .equal
        vm.addExpenseItem()
        vm.expenseItems[1].amount = "20.00"
        vm.expenseItems[1].splitMethod = .equal
        vm.selectedGroup = Self.testGroup
        vm.members = Self.testMembers

        await vm.saveExpense()

        let request = mock.lastBatchSplitExpenseRequest
        #expect(request?.p_currency == "USD")
        #expect(request?.p_expenses[0].participants.count == 4)
        #expect(request?.p_expenses[1].participants.count == 4)
    }

    @Test func usesInjectedUserIdForFetchingGroups() async {
        let customUserId = "custom-user-123"
        let mockGroup = MockGroupService()
        let vm = makeViewModel(currentUserId: customUserId, groupService: mockGroup)

        await vm.fetchGroups()

        #expect(mockGroup.lastFetchGroupsUserId == customUserId)
    }

    @Test func usesInjectedUserIdForSavingPersonalExpense() async {
        let customUserId = "custom-user-456"
        let mock = MockExpenseService()
        let vm = makeViewModel(currentUserId: customUserId, expenseService: mock)
        vm.expenseItems[0].amount = "25.50"
        vm.selectedGroup = nil

        await vm.saveExpense()

        #expect(mock.lastPersonalExpenseRequest?.p_user_id == customUserId)
    }

    @Test func usesInjectedUserIdForSavingGroupExpense() async {
        let customUserId = "custom-user-789"
        let mock = MockExpenseService()
        let vm = makeViewModel(currentUserId: customUserId, expenseService: mock)
        vm.expenseItems[0].amount = "60.00"
        vm.selectedGroup = Self.testGroup
        vm.members = Self.testMembers
        vm.expenseItems[0].splitMethod = .equal

        await vm.saveExpense()

        #expect(mock.lastSplitExpenseRequest?.p_user_id == customUserId)
    }

    @Test func fetchCategoriesSetsCategories() async {
        let mockCat = MockCategoryService()
        mockCat.categoriesToReturn = [Self.testCategoryFood, Self.testCategoryEntertainment]
        let vm = makeViewModel(categoryService: mockCat)

        await vm.fetchCategories()

        #expect(vm.categories.count == 2)
    }

    @Test func fetchCategoriesSetsIsLoadingToFalseAfterSuccess() async {
        let mockCat = MockCategoryService()
        let vm = makeViewModel(categoryService: mockCat)

        await vm.fetchCategories()

        #expect(vm.isLoadingCategories == false)
    }

    @Test func fetchCategoriesSetsErrorOnFailure() async {
        let mockCat = MockCategoryService()
        mockCat.shouldThrow = true
        let vm = makeViewModel(categoryService: mockCat)

        await vm.fetchCategories()

        #expect(vm.categories.isEmpty)
        #expect(vm.showError == true)
        #expect(vm.errorMessage != nil)
    }

    @Test func fetchCategoriesPassesCurrentUserId() async {
        let mockCat = MockCategoryService()
        let vm = makeViewModel(categoryService: mockCat)

        await vm.fetchCategories()

        #expect(mockCat.lastFetchCategoriesUserId == Self.testCurrentUserId)
    }

    private static let testExpenseId = UUID(uuidString: "ee000000-0000-0000-0000-000000000001")!

    private static var testExpense: Expense {
        Expense(
            id: testExpenseId,
            amount: 42.50,
            category: testCategoryFood,
            description: "Test lunch",
            date: Date(),
            currency: "USD"
        )
    }

    private static var testExpenseDetail: ExpenseDetail {
        ExpenseDetail(
            expense: ExpenseDetailData(
                id: testExpenseId,
                paid_by: UUID(uuidString: testCurrentUserId)!,
                amount: 42.50,
                currency: "USD",
                category: "Food & Dining",
                description: "Test lunch",
                date: "2026-02-08",
                split_type: nil,
                group_id: nil
            ),
            splits: []
        )
    }

    private static var testGroupExpenseDetail: ExpenseDetail {
        ExpenseDetail(
            expense: ExpenseDetailData(
                id: testExpenseId,
                paid_by: UUID(uuidString: testCurrentUserId)!,
                amount: 60.0,
                currency: "USD",
                category: "Entertainment",
                description: "Movie",
                date: "2026-02-08",
                split_type: "equal",
                group_id: testGroupId
            ),
            splits: [
                ExpenseSplitDetail(user_id: testUserId, display_name: "Alice", amount: 20.0, percentage: nil, is_settled: false),
                ExpenseSplitDetail(user_id: testUserId2, display_name: "Bob", amount: 20.0, percentage: nil, is_settled: false),
                ExpenseSplitDetail(user_id: testUserId3, display_name: "Charlie", amount: 20.0, percentage: nil, is_settled: false),
            ]
        )
    }

    private static var testSettledExpenseDetail: ExpenseDetail {
        ExpenseDetail(
            expense: ExpenseDetailData(
                id: testExpenseId,
                paid_by: UUID(uuidString: testCurrentUserId)!,
                amount: 60.0,
                currency: "USD",
                category: "Entertainment",
                description: "Movie",
                date: "2026-02-08",
                split_type: "equal",
                group_id: testGroupId
            ),
            splits: [
                ExpenseSplitDetail(user_id: testUserId, display_name: "Alice", amount: 20.0, percentage: nil, is_settled: true),
                ExpenseSplitDetail(user_id: testUserId2, display_name: "Bob", amount: 20.0, percentage: nil, is_settled: false),
                ExpenseSplitDetail(user_id: testUserId3, display_name: "Charlie", amount: 20.0, percentage: nil, is_settled: false),
            ]
        )
    }

    @Test func editModeDefaultEditingExpenseIsNil() {
        let vm = makeViewModel()
        #expect(vm.editingExpense == nil)
    }

    @Test func editModeIsEditModeIsFalseByDefault() {
        let vm = makeViewModel()
        #expect(vm.isEditMode == false)
    }

    @Test func editModeIsEditModeIsTrueWhenExpenseProvided() {
        let vm = makeViewModel(editingExpense: Self.testExpense)
        #expect(vm.isEditMode == true)
    }

    @Test func editModeDefaultIsLoadingDetailsIsFalse() {
        let vm = makeViewModel()
        #expect(vm.isLoadingDetails == false)
    }

    @Test func editModeDefaultIsDeletingIsFalse() {
        let vm = makeViewModel()
        #expect(vm.isDeleting == false)
    }

    @Test func editModeDefaultShowDeleteConfirmationIsFalse() {
        let vm = makeViewModel()
        #expect(vm.showDeleteConfirmation == false)
    }

    @Test func editModeDefaultDidDeleteIsFalse() {
        let vm = makeViewModel()
        #expect(vm.didDelete == false)
    }

    @Test func editModeDefaultHasSettledSplitsIsFalse() {
        let vm = makeViewModel()
        #expect(vm.hasSettledSplits == false)
    }

    @Test func loadExpenseDetailsPopulatesPersonalExpense() async {
        let mock = MockExpenseService()
        mock.expenseDetailToReturn = Self.testExpenseDetail
        let vm = makeViewModel(expenseService: mock, editingExpense: Self.testExpense)

        await vm.loadExpenseDetails()

        #expect(vm.expenseItems[0].amount == "42.5")
        #expect(vm.expenseItems[0].note == "Test lunch")
        #expect(vm.selectedGroup == nil)
        #expect(vm.isLoadingDetails == false)
        #expect(mock.fetchExpenseDetailsCallCount == 1)
    }

    @Test func loadExpenseDetailsPopulatesGroupExpense() async {
        let mock = MockExpenseService()
        mock.expenseDetailToReturn = Self.testGroupExpenseDetail
        let mockGroup = MockGroupService()
        mockGroup.groupsToReturn = [Self.testGroup]
        mockGroup.membersToReturn = Self.testMembers
        let vm = makeViewModel(expenseService: mock, groupService: mockGroup, editingExpense: Self.testExpense)

        await vm.loadExpenseDetails()

        #expect(vm.expenseItems[0].amount == "60.0")
        #expect(vm.expenseItems[0].splitMethod == .equal)
        #expect(vm.selectedGroup?.id == Self.testGroupId)
    }

    @Test func loadExpenseDetailsSetsHasSettledSplitsWhenSettled() async {
        let mock = MockExpenseService()
        mock.expenseDetailToReturn = Self.testSettledExpenseDetail
        let mockGroup = MockGroupService()
        mockGroup.groupsToReturn = [Self.testGroup]
        mockGroup.membersToReturn = Self.testMembers
        let vm = makeViewModel(expenseService: mock, groupService: mockGroup, editingExpense: Self.testExpense)

        await vm.loadExpenseDetails()

        #expect(vm.hasSettledSplits == true)
    }

    @Test func loadExpenseDetailsSetsErrorOnFailure() async {
        let mock = MockExpenseService()
        mock.shouldThrow = true
        let vm = makeViewModel(expenseService: mock, editingExpense: Self.testExpense)

        await vm.loadExpenseDetails()

        #expect(vm.showError == true)
        #expect(vm.isLoadingDetails == false)
    }

    @Test func updateExpenseCallsServiceWithCorrectRequest() async {
        let mock = MockExpenseService()
        mock.expenseDetailToReturn = Self.testExpenseDetail
        let vm = makeViewModel(expenseService: mock, editingExpense: Self.testExpense)
        vm.expenseItems[0].amount = "55.00"
        vm.expenseItems[0].note = "Updated lunch"

        await vm.updateExpense()

        #expect(mock.updateExpenseCallCount == 1)
        #expect(mock.lastUpdateExpenseRequest?.p_expense_id == Self.testExpenseId.uuidString)
        #expect(mock.lastUpdateExpenseRequest?.p_amount == 55.0)
    }

    @Test func updateExpenseSetsDidSaveOnSuccess() async {
        let mock = MockExpenseService()
        let vm = makeViewModel(expenseService: mock, editingExpense: Self.testExpense)
        vm.expenseItems[0].amount = "55.00"

        await vm.updateExpense()

        #expect(vm.didSave == true)
    }

    @Test func updateExpenseSetsErrorOnFailure() async {
        let mock = MockExpenseService()
        mock.shouldThrow = true
        let vm = makeViewModel(expenseService: mock, editingExpense: Self.testExpense)
        vm.expenseItems[0].amount = "55.00"

        await vm.updateExpense()

        #expect(vm.showError == true)
    }

    @Test func deleteExpenseCallsService() async {
        let mock = MockExpenseService()
        let vm = makeViewModel(expenseService: mock, editingExpense: Self.testExpense)

        await vm.deleteExpense()

        #expect(mock.deleteExpenseCallCount == 1)
        #expect(mock.lastDeleteExpenseRequest?.p_expense_id == Self.testExpenseId.uuidString)
    }

    @Test func deleteExpenseSetsDidDelete() async {
        let mock = MockExpenseService()
        let vm = makeViewModel(expenseService: mock, editingExpense: Self.testExpense)

        await vm.deleteExpense()

        #expect(vm.didDelete == true)
    }

    @Test func deleteExpenseSetsErrorOnFailure() async {
        let mock = MockExpenseService()
        mock.shouldThrow = true
        let vm = makeViewModel(expenseService: mock, editingExpense: Self.testExpense)

        await vm.deleteExpense()

        #expect(vm.showError == true)
        #expect(vm.didDelete == false)
    }

    @Test func saveExpenseCallsUpdateWhenInEditMode() async {
        let mock = MockExpenseService()
        let vm = makeViewModel(expenseService: mock, editingExpense: Self.testExpense)
        vm.expenseItems[0].amount = "25.50"

        await vm.saveExpense()

        #expect(mock.updateExpenseCallCount == 1)
        #expect(mock.addPersonalExpenseCallCount == 0)
    }
}
