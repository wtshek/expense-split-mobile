import Testing
import Foundation
import SwiftUI
@testable import splitwise_2_0

@MainActor
struct AddExpenseViewModelTests {

    // MARK: - Test helpers

    private static let testGroupId = UUID(uuidString: "660e8400-e29b-41d4-a716-446655440000")!
    private static let testUserId = UUID(uuidString: "770e8400-e29b-41d4-a716-446655440000")!
    private static let testUserId2 = UUID(uuidString: "880e8400-e29b-41d4-a716-446655440000")!
    private static let testUserId3 = UUID(uuidString: "990e8400-e29b-41d4-a716-446655440000")!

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
        expenseService: ExpenseServiceProtocol = MockExpenseService(),
        groupService: GroupServiceProtocol = MockGroupService()
    ) -> AddExpenseViewModel {
        AddExpenseViewModel(expenseService: expenseService, groupService: groupService)
    }

    // MARK: - Default state

    @Test func defaultExpenseNameIsEmpty() {
        let vm = makeViewModel()
        #expect(vm.expenseName == "")
    }

    @Test func defaultAmountIsEmpty() {
        let vm = makeViewModel()
        #expect(vm.amount == "")
    }

    @Test func defaultCategoryIsOther() {
        let vm = makeViewModel()
        #expect(vm.selectedCategory == .other)
    }

    @Test func defaultGroupIsNil() {
        let vm = makeViewModel()
        #expect(vm.selectedGroup == nil)
    }

    @Test func defaultSplitMethodIsEqual() {
        let vm = makeViewModel()
        #expect(vm.splitMethod == .equal)
    }

    @Test func defaultNoteIsEmpty() {
        let vm = makeViewModel()
        #expect(vm.note == "")
    }

    @Test func defaultPickersAreClosed() {
        let vm = makeViewModel()
        #expect(vm.showCategoryPicker == false)
        #expect(vm.showGroupPicker == false)
    }

    @Test func defaultShowSplitDetailsIsFalse() {
        let vm = makeViewModel()
        #expect(vm.showSplitDetails == false)
    }

    @Test func defaultPercentageSplitsIsEmpty() {
        let vm = makeViewModel()
        #expect(vm.percentageSplits.isEmpty)
    }

    @Test func defaultExactSplitsIsEmpty() {
        let vm = makeViewModel()
        #expect(vm.exactSplits.isEmpty)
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

    // MARK: - Validation

    @Test func isValidReturnsFalseWhenNameIsEmpty() {
        let vm = makeViewModel()
        vm.expenseName = ""
        vm.amount = "10.00"
        #expect(vm.isValid == false)
    }

    @Test func isValidReturnsFalseWhenAmountIsEmpty() {
        let vm = makeViewModel()
        vm.expenseName = "Lunch"
        vm.amount = ""
        #expect(vm.isValid == false)
    }

    @Test func isValidReturnsFalseWhenAmountIsZero() {
        let vm = makeViewModel()
        vm.expenseName = "Lunch"
        vm.amount = "0"
        #expect(vm.isValid == false)
    }

    @Test func isValidReturnsFalseWhenAmountIsNonNumeric() {
        let vm = makeViewModel()
        vm.expenseName = "Lunch"
        vm.amount = "abc"
        #expect(vm.isValid == false)
    }

    @Test func isValidReturnsTrueWhenValid() {
        let vm = makeViewModel()
        vm.expenseName = "Lunch"
        vm.amount = "25.50"
        #expect(vm.isValid == true)
    }

    // MARK: - Group expense state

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

    @Test func categoryDisplayNameReturnsCorrectValue() {
        let vm = makeViewModel()
        vm.selectedCategory = .foodAndDining
        #expect(vm.categoryDisplayName == "Food & Dining")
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

    // MARK: - groupMembers computed property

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
        let currentUserId = UUID(uuidString: AddExpenseViewModel.currentUserId)!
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

    // MARK: - initializeSplits

    @Test func initializeSplitsPopulatesSplitsForMembers() {
        let vm = makeViewModel()
        vm.selectedGroup = Self.testGroup
        vm.members = Self.testMembers
        vm.initializeSplits()
        let memberIds = Self.testMembers.map { $0.user_id.uuidString }
        #expect(vm.percentageSplits.count == memberIds.count)
        #expect(vm.exactSplits.count == memberIds.count)
        for memberId in memberIds {
            #expect(vm.percentageSplits[memberId] != nil)
            #expect(vm.exactSplits[memberId] != nil)
        }
    }

    @Test func initializeSplitsClearsWhenNoGroup() {
        let vm = makeViewModel()
        vm.selectedGroup = Self.testGroup
        vm.members = Self.testMembers
        vm.initializeSplits()
        vm.selectedGroup = nil
        vm.members = []
        vm.initializeSplits()
        #expect(vm.percentageSplits.isEmpty)
        #expect(vm.exactSplits.isEmpty)
    }

    // MARK: - Saving state defaults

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

    @Test func currentUserIdIsHardcoded() {
        #expect(AddExpenseViewModel.currentUserId == "b2c3d4e5-f6a7-8901-bcde-f12345678901")
    }

    // MARK: - saveExpense

    @Test func savePersonalExpenseCallsAddPersonalExpense() async {
        let mock = MockExpenseService()
        let vm = makeViewModel(expenseService: mock)
        vm.expenseName = "Lunch"
        vm.amount = "25.50"
        vm.selectedCategory = .foodAndDining
        vm.selectedGroup = nil

        await vm.saveExpense()

        #expect(mock.addPersonalExpenseCallCount == 1)
        #expect(mock.addExpenseWithSplitCallCount == 0)
        #expect(mock.lastPersonalExpenseRequest?.p_user_id == AddExpenseViewModel.currentUserId)
        #expect(mock.lastPersonalExpenseRequest?.p_amount == 25.50)
        #expect(mock.lastPersonalExpenseRequest?.p_category == "Food & Dining")
        #expect(mock.lastPersonalExpenseRequest?.p_description == "Lunch")
        #expect(mock.lastPersonalExpenseRequest?.p_currency == "USD")
    }

    @Test func saveGroupExpenseCallsAddExpenseWithSplit() async {
        let mock = MockExpenseService()
        let vm = makeViewModel(expenseService: mock)
        vm.expenseName = "Movie"
        vm.amount = "60.00"
        vm.selectedCategory = .entertainment
        vm.selectedGroup = Self.testGroup
        vm.members = Self.testMembers
        vm.splitMethod = .equal

        await vm.saveExpense()

        #expect(mock.addExpenseWithSplitCallCount == 1)
        #expect(mock.addPersonalExpenseCallCount == 0)
        #expect(mock.lastSplitExpenseRequest?.p_split_type == "equal")
        #expect(mock.lastSplitExpenseRequest?.p_user_id == AddExpenseViewModel.currentUserId)
        #expect(mock.lastSplitExpenseRequest?.p_amount == 60.0)
        #expect(mock.lastSplitExpenseRequest?.p_group_id == Self.testGroupId.uuidString)
    }

    @Test func saveExpenseSetsDidSaveOnSuccess() async {
        let mock = MockExpenseService()
        let vm = makeViewModel(expenseService: mock)
        vm.expenseName = "Test"
        vm.amount = "10.00"

        await vm.saveExpense()

        #expect(vm.didSave == true)
    }

    @Test func saveExpenseSetsErrorOnFailure() async {
        let mock = MockExpenseService()
        mock.shouldThrow = true
        let vm = makeViewModel(expenseService: mock)
        vm.expenseName = "Test"
        vm.amount = "10.00"

        await vm.saveExpense()

        #expect(vm.didSave == false)
        #expect(vm.showError == true)
        #expect(vm.errorMessage != nil)
    }

    @Test func saveExpenseSetIsSavingToFalseAfterCompletion() async {
        let mock = MockExpenseService()
        let vm = makeViewModel(expenseService: mock)
        vm.expenseName = "Test"
        vm.amount = "10.00"

        await vm.saveExpense()

        #expect(vm.isSaving == false)
    }

    @Test func saveExpenseSetIsSavingToFalseAfterFailure() async {
        let mock = MockExpenseService()
        mock.shouldThrow = true
        let vm = makeViewModel(expenseService: mock)
        vm.expenseName = "Test"
        vm.amount = "10.00"

        await vm.saveExpense()

        #expect(vm.isSaving == false)
    }

    // MARK: - Participant building

    @Test func equalSplitBuildsCorrectParticipantCount() async {
        let mock = MockExpenseService()
        let vm = makeViewModel(expenseService: mock)
        vm.expenseName = "Dinner"
        vm.amount = "100.00"
        vm.selectedGroup = Self.testGroup
        vm.members = Self.testMembers
        vm.splitMethod = .equal

        await vm.saveExpense()

        let participants = mock.lastSplitExpenseRequest?.p_participants
        // 3 members + current user = 4
        #expect(participants?.count == 4)
    }

    @Test func equalSplitSendsOnlyUserIds() async {
        let mock = MockExpenseService()
        let vm = makeViewModel(expenseService: mock)
        vm.expenseName = "Dinner"
        vm.amount = "100.00"
        vm.selectedGroup = Self.testGroup
        vm.members = Self.testMembers
        vm.splitMethod = .equal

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
        vm.expenseName = "Dinner"
        vm.amount = "100.00"
        vm.selectedGroup = Self.testGroup
        vm.members = Self.testMembers
        vm.splitMethod = .equal

        await vm.saveExpense()

        let participantIds = mock.lastSplitExpenseRequest?.p_participants.map(\.user_id) ?? []
        #expect(participantIds.contains(AddExpenseViewModel.currentUserId))
        #expect(participantIds.contains(Self.testUserId.uuidString))
        #expect(participantIds.contains(Self.testUserId2.uuidString))
        #expect(participantIds.contains(Self.testUserId3.uuidString))
    }

    @Test func dateFormattingProducesCorrectFormat() async {
        let mock = MockExpenseService()
        let vm = makeViewModel(expenseService: mock)
        vm.expenseName = "Test"
        vm.amount = "10.00"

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
        vm.expenseName = "Dinner"
        vm.amount = "100.00"
        vm.selectedGroup = Self.testGroup
        vm.members = Self.testMembers
        vm.splitMethod = .percentage
        vm.initializeSplits()
        let aliceId = Self.testUserId.uuidString
        vm.percentageSplits[aliceId] = "50"

        await vm.saveExpense()

        let participants = mock.lastSplitExpenseRequest?.p_participants ?? []
        let aliceParticipant = participants.first { $0.user_id == aliceId }
        #expect(aliceParticipant?.percentage == 50.0)
    }

    @Test func exactSplitSendsRawAmounts() async {
        let mock = MockExpenseService()
        let vm = makeViewModel(expenseService: mock)
        vm.expenseName = "Dinner"
        vm.amount = "100.00"
        vm.selectedGroup = Self.testGroup
        vm.members = Self.testMembers
        vm.splitMethod = .exact
        vm.initializeSplits()
        let aliceId = Self.testUserId.uuidString
        vm.exactSplits[aliceId] = "50"

        await vm.saveExpense()

        let participants = mock.lastSplitExpenseRequest?.p_participants ?? []
        let aliceParticipant = participants.first { $0.user_id == aliceId }
        #expect(aliceParticipant?.amount == 50.0)
        #expect(aliceParticipant?.percentage == nil)
    }

    // MARK: - fetchGroups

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

        #expect(mockGroup.lastFetchGroupsUserId == AddExpenseViewModel.currentUserId)
    }

    // MARK: - fetchMembers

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
}
