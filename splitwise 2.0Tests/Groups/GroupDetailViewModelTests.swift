import Testing
import Foundation
@testable import splitwise_2_0

@MainActor
struct GroupDetailViewModelTests {

    private static let testGroupId = "group-123"
    private static let testUserId = "user-456"

    private static func makeSampleDetail() -> GroupDetail {
        GroupDetail(
            group: GroupInfo(
                id: UUID(uuidString: "550e8400-e29b-41d4-a716-446655440000")!,
                name: "Roommates",
                description: "Shared apartment",
                createdAt: "2026-01-15T10:30:00+00:00"
            ),
            members: [
                MemberBalance(userId: UUID(), displayName: "Alice", avatarUrl: nil, balanceWithUser: Decimal(string: "25.50")!),
                MemberBalance(userId: UUID(), displayName: "Bob", avatarUrl: nil, balanceWithUser: Decimal(string: "-10.00")!),
                MemberBalance(userId: UUID(), displayName: "Charlie", avatarUrl: nil, balanceWithUser: Decimal.zero),
            ],
            recentTransactions: [],
            totalBalance: Decimal(string: "15.50")!
        )
    }

    private func makeViewModel(
        groupId: String = testGroupId,
        currentUserId: String = testUserId,
        groupService: MockGroupService = MockGroupService()
    ) -> GroupDetailViewModel {
        GroupDetailViewModel(groupId: groupId, currentUserId: currentUserId, groupService: groupService)
    }

    @Test func testDefaultIsLoadingIsFalse() {
        let vm = makeViewModel()
        #expect(vm.isLoading == false)
    }

    @Test func testDefaultGroupDetailIsNil() {
        let vm = makeViewModel()
        #expect(vm.groupDetail == nil)
    }

    @Test func testFetchGroupDetailCallsServiceWithParams() async {
        let mock = MockGroupService()
        mock.groupDetailToReturn = Self.makeSampleDetail()
        let vm = makeViewModel(groupService: mock)

        await vm.fetchGroupDetail()

        #expect(mock.lastFetchGroupDetailParams?.groupId == Self.testGroupId)
        #expect(mock.lastFetchGroupDetailParams?.userId == Self.testUserId)
    }

    @Test func testFetchGroupDetailUpdatesDetailOnSuccess() async {
        let mock = MockGroupService()
        mock.groupDetailToReturn = Self.makeSampleDetail()
        let vm = makeViewModel(groupService: mock)

        await vm.fetchGroupDetail()

        #expect(vm.groupDetail != nil)
        #expect(vm.groupDetail?.group.name == "Roommates")
    }

    @Test func testFetchGroupDetailSetsErrorOnFailure() async {
        let mock = MockGroupService()
        mock.shouldThrow = true
        let vm = makeViewModel(groupService: mock)

        await vm.fetchGroupDetail()

        #expect(vm.showError == true)
        #expect(vm.errorMessage != nil)
    }

    @Test func testGroupNameReturnsEmptyWhenNoDetail() {
        let vm = makeViewModel()
        #expect(vm.groupName == "")
    }

    @Test func testGroupNameReturnsNameWhenDetailLoaded() async {
        let mock = MockGroupService()
        mock.groupDetailToReturn = Self.makeSampleDetail()
        let vm = makeViewModel(groupService: mock)

        await vm.fetchGroupDetail()

        #expect(vm.groupName == "Roommates")
    }

    @Test func testMembersWhoOweYouFiltersPositiveBalances() async {
        let mock = MockGroupService()
        mock.groupDetailToReturn = Self.makeSampleDetail()
        let vm = makeViewModel(groupService: mock)

        await vm.fetchGroupDetail()

        #expect(vm.membersWhoOweYou.count == 1)
        #expect(vm.membersWhoOweYou[0].displayName == "Alice")
    }

    @Test func testMembersYouOweFiltersNegativeBalances() async {
        let mock = MockGroupService()
        mock.groupDetailToReturn = Self.makeSampleDetail()
        let vm = makeViewModel(groupService: mock)

        await vm.fetchGroupDetail()

        #expect(vm.membersYouOwe.count == 1)
        #expect(vm.membersYouOwe[0].displayName == "Bob")
    }

    @Test func testSettledMembersFiltersZeroBalances() async {
        let mock = MockGroupService()
        mock.groupDetailToReturn = Self.makeSampleDetail()
        let vm = makeViewModel(groupService: mock)

        await vm.fetchGroupDetail()

        #expect(vm.settledMembers.count == 1)
        #expect(vm.settledMembers[0].displayName == "Charlie")
    }
}
