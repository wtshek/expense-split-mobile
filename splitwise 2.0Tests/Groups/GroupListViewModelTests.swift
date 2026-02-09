import Testing
import Foundation
@testable import splitwise_2_0

@MainActor
struct GroupListViewModelTests {

    private static let testUserId = "test-user-id-123"

    private static func makeSampleGroups() -> [GroupWithBalance] {
        [
            GroupWithBalance(id: UUID(), name: "Roommates", description: "Rent", memberCount: 3, netBalance: Decimal(string: "45.50")!, currency: "USD"),
            GroupWithBalance(id: UUID(), name: "Trip", description: nil, memberCount: 4, netBalance: Decimal(string: "-20.00")!, currency: "USD"),
            GroupWithBalance(id: UUID(), name: "Office", description: "Lunch", memberCount: 5, netBalance: Decimal.zero, currency: "USD"),
        ]
    }

    private func makeViewModel(
        currentUserId: String = testUserId,
        groupService: MockGroupService = MockGroupService()
    ) -> GroupListViewModel {
        GroupListViewModel(currentUserId: currentUserId, groupService: groupService)
    }

    @Test func testDefaultIsLoadingIsFalse() {
        let vm = makeViewModel()
        #expect(vm.isLoading == false)
    }

    @Test func testDefaultGroupsIsEmpty() {
        let vm = makeViewModel()
        #expect(vm.groups.isEmpty)
    }

    @Test func testFetchGroupsCallsServiceWithUserId() async {
        let mock = MockGroupService()
        let vm = makeViewModel(groupService: mock)

        await vm.fetchGroups()

        #expect(mock.lastFetchGroupsWithBalancesUserId == Self.testUserId)
    }

    @Test func testFetchGroupsUpdatesGroupsOnSuccess() async {
        let mock = MockGroupService()
        mock.groupsWithBalancesToReturn = Self.makeSampleGroups()
        let vm = makeViewModel(groupService: mock)

        await vm.fetchGroups()

        #expect(vm.groups.count == 3)
    }

    @Test func testFetchGroupsSetsErrorOnFailure() async {
        let mock = MockGroupService()
        mock.shouldThrow = true
        let vm = makeViewModel(groupService: mock)

        await vm.fetchGroups()

        #expect(vm.showError == true)
        #expect(vm.errorMessage != nil)
    }

    @Test func testFetchGroupsSetsIsLoadingToFalseAfterSuccess() async {
        let mock = MockGroupService()
        let vm = makeViewModel(groupService: mock)

        await vm.fetchGroups()

        #expect(vm.isLoading == false)
    }

    @Test func testFetchGroupsSetsIsLoadingToFalseAfterFailure() async {
        let mock = MockGroupService()
        mock.shouldThrow = true
        let vm = makeViewModel(groupService: mock)

        await vm.fetchGroups()

        #expect(vm.isLoading == false)
    }

    @Test func testTotalOwedToYouSumsPositiveBalances() async {
        let mock = MockGroupService()
        mock.groupsWithBalancesToReturn = Self.makeSampleGroups()
        let vm = makeViewModel(groupService: mock)

        await vm.fetchGroups()

        #expect(vm.totalOwedToYou == Decimal(string: "45.50")!)
    }

    @Test func testTotalYouOweSumsNegativeBalances() async {
        let mock = MockGroupService()
        mock.groupsWithBalancesToReturn = Self.makeSampleGroups()
        let vm = makeViewModel(groupService: mock)

        await vm.fetchGroups()

        #expect(vm.totalYouOwe == Decimal(string: "-20.00")!)
    }

    @Test func testOverallBalanceIsNetOfBoth() async {
        let mock = MockGroupService()
        mock.groupsWithBalancesToReturn = Self.makeSampleGroups()
        let vm = makeViewModel(groupService: mock)

        await vm.fetchGroups()

        #expect(vm.overallBalance == Decimal(string: "25.50")!)
    }

    @Test func testFetchGroupsDoesNothingForEmptyUserId() async {
        let mock = MockGroupService()
        let vm = makeViewModel(currentUserId: "", groupService: mock)

        await vm.fetchGroups()

        #expect(mock.lastFetchGroupsWithBalancesUserId == nil)
    }
}
