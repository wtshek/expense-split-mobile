import Testing
import Foundation
@testable import splitwise_2_0

@MainActor
struct CreateGroupViewModelTests {

    private static let testUserId = "test-user-id-123"
    private static let testGroupId = UUID()

    private static func makeSampleGroup() -> GroupResponse {
        GroupResponse(id: testGroupId, name: "Test Group", description: "A test group")
    }

    private func makeViewModel(
        currentUserId: String = testUserId,
        groupService: MockGroupService = MockGroupService()
    ) -> CreateGroupViewModel {
        CreateGroupViewModel(currentUserId: currentUserId, groupService: groupService)
    }

    @Test func testDefaultNameIsEmpty() {
        let vm = makeViewModel()
        #expect(vm.name == "")
    }

    @Test func testDefaultDescriptionIsEmpty() {
        let vm = makeViewModel()
        #expect(vm.description == "")
    }

    @Test func testDefaultIsCreatingIsFalse() {
        let vm = makeViewModel()
        #expect(vm.isCreating == false)
    }

    @Test func testDefaultShowErrorIsFalse() {
        let vm = makeViewModel()
        #expect(vm.showError == false)
    }

    @Test func testDefaultCreatedGroupIdIsNil() {
        let vm = makeViewModel()
        #expect(vm.createdGroupId == nil)
    }

    @Test func testCanCreateIsFalseWhenNameIsEmpty() {
        let vm = makeViewModel()
        vm.name = ""
        #expect(vm.canCreate == false)
    }

    @Test func testCanCreateIsFalseWhenNameIsWhitespaceOnly() {
        let vm = makeViewModel()
        vm.name = "   "
        #expect(vm.canCreate == false)
    }

    @Test func testCanCreateIsTrueWhenNameIsNonEmpty() {
        let vm = makeViewModel()
        vm.name = "My Group"
        #expect(vm.canCreate == true)
    }

    @Test func testCreateGroupCallsServiceWithCorrectParams() async {
        let mock = MockGroupService()
        mock.groupToReturn = Self.makeSampleGroup()
        let vm = makeViewModel(groupService: mock)
        vm.name = "Trip Fund"
        vm.description = "For our trip"

        await vm.createGroup()

        #expect(mock.createGroupCallCount == 1)
        #expect(mock.lastCreateGroupParams?.name == "Trip Fund")
        #expect(mock.lastCreateGroupParams?.description == "For our trip")
    }

    @Test func testCreateGroupSetsCreatedGroupIdOnSuccess() async {
        let mock = MockGroupService()
        mock.groupToReturn = Self.makeSampleGroup()
        let vm = makeViewModel(groupService: mock)
        vm.name = "Test Group"

        await vm.createGroup()

        #expect(vm.createdGroupId == Self.testGroupId.uuidString)
    }

    @Test func testCreateGroupSetsErrorOnFailure() async {
        let mock = MockGroupService()
        mock.shouldThrow = true
        let vm = makeViewModel(groupService: mock)
        vm.name = "Test Group"

        await vm.createGroup()

        #expect(vm.showError == true)
        #expect(vm.errorMessage != nil)
    }

    @Test func testCreateGroupDoesNothingWhenCanCreateIsFalse() async {
        let mock = MockGroupService()
        let vm = makeViewModel(groupService: mock)
        vm.name = ""

        await vm.createGroup()

        #expect(mock.createGroupCallCount == 0)
    }

    @Test func testIsCreatingIsFalseAfterSuccess() async {
        let mock = MockGroupService()
        mock.groupToReturn = Self.makeSampleGroup()
        let vm = makeViewModel(groupService: mock)
        vm.name = "Test Group"

        await vm.createGroup()

        #expect(vm.isCreating == false)
    }

    @Test func testIsCreatingIsFalseAfterFailure() async {
        let mock = MockGroupService()
        mock.shouldThrow = true
        let vm = makeViewModel(groupService: mock)
        vm.name = "Test Group"

        await vm.createGroup()

        #expect(vm.isCreating == false)
    }

    @Test func testCreatedGroupIdIsNilOnFailure() async {
        let mock = MockGroupService()
        mock.shouldThrow = true
        let vm = makeViewModel(groupService: mock)
        vm.name = "Test Group"

        await vm.createGroup()

        #expect(vm.createdGroupId == nil)
    }

    @Test func testCreateGroupTrimsNameBeforeSending() async {
        let mock = MockGroupService()
        mock.groupToReturn = Self.makeSampleGroup()
        let vm = makeViewModel(groupService: mock)
        vm.name = "  Trip Fund  "

        await vm.createGroup()

        #expect(mock.lastCreateGroupParams?.name == "Trip Fund")
    }

    @Test func testCreateGroupSendsNilDescriptionWhenEmpty() async {
        let mock = MockGroupService()
        mock.groupToReturn = Self.makeSampleGroup()
        let vm = makeViewModel(groupService: mock)
        vm.name = "Test Group"
        vm.description = ""

        await vm.createGroup()

        #expect(mock.lastCreateGroupParams?.description == nil)
    }
}
