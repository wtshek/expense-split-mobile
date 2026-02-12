import Testing
import Foundation
@testable import splitwise_2_0

@MainActor
struct GroupTransactionsViewModelTests {

    private static let testGroupId = "group-123"
    private static let testUserId = "user-456"

    private static func makeSampleTransactions(count: Int = 5) -> [GroupTransaction] {
        (0..<count).map { i in
            GroupTransaction(
                id: UUID(),
                paidBy: UUID(),
                paidByName: "User \(i)",
                paidByAvatar: nil,
                amount: Decimal(i * 10 + 10),
                description: "Expense \(i)",
                date: "2026-02-0\(min(i + 1, 9))",
                category: "food",
                splitType: "equal",
                yourShare: Decimal(i * 5 + 5),
                isPayer: i == 0
            )
        }
    }

    private static func makeSampleMembers() -> [MemberBalance] {
        [
            MemberBalance(userId: UUID(), displayName: "Alice", avatarUrl: nil, balanceWithUser: 25),
            MemberBalance(userId: UUID(), displayName: "Bob", avatarUrl: nil, balanceWithUser: -10),
        ]
    }

    private func makeViewModel(
        groupId: String = testGroupId,
        currentUserId: String = testUserId,
        members: [MemberBalance]? = nil,
        groupService: MockGroupService = MockGroupService()
    ) -> GroupTransactionsViewModel {
        let resolvedMembers = members ?? Self.makeSampleMembers()
        return GroupTransactionsViewModel(
            groupId: groupId,
            currentUserId: currentUserId,
            members: resolvedMembers,
            groupService: groupService
        )
    }

    @Test func testDefaultIsLoadingIsFalse() {
        let vm = makeViewModel()
        #expect(vm.isLoading == false)
    }

    @Test func testDefaultTransactionsIsEmpty() {
        let vm = makeViewModel()
        #expect(vm.transactions.isEmpty)
    }

    @Test func testFetchTransactionsCallsServiceWithParams() async {
        let mock = MockGroupService()
        mock.groupTransactionsToReturn = GroupTransactionsResponse(
            transactions: [], hasMore: false, totalCount: nil
        )
        let vm = makeViewModel(groupService: mock)

        await vm.fetchTransactions()

        #expect(mock.lastFetchTransactionsParams?.groupId == Self.testGroupId)
        #expect(mock.lastFetchTransactionsParams?.userId == Self.testUserId)
    }

    @Test func testFetchTransactionsUpdatesTransactionsOnSuccess() async {
        let mock = MockGroupService()
        let transactions = Self.makeSampleTransactions(count: 3)
        mock.groupTransactionsToReturn = GroupTransactionsResponse(
            transactions: transactions, hasMore: false, totalCount: nil
        )
        let vm = makeViewModel(groupService: mock)

        await vm.fetchTransactions()

        #expect(vm.transactions.count == 3)
    }

    @Test func testFetchTransactionsSetsHasMore() async {
        let mock = MockGroupService()
        mock.groupTransactionsToReturn = GroupTransactionsResponse(
            transactions: Self.makeSampleTransactions(count: 2), hasMore: true, totalCount: nil
        )
        let vm = makeViewModel(groupService: mock)

        await vm.fetchTransactions()

        #expect(vm.hasMore == true)
    }

    @Test func testLoadMoreAppendsTransactions() async {
        let mock = MockGroupService()
        let firstBatch = Self.makeSampleTransactions(count: 3)
        mock.groupTransactionsToReturn = GroupTransactionsResponse(
            transactions: firstBatch, hasMore: true, totalCount: nil
        )
        let vm = makeViewModel(groupService: mock)

        await vm.fetchTransactions()
        #expect(vm.transactions.count == 3)

        let secondBatch = Self.makeSampleTransactions(count: 2)
        mock.groupTransactionsToReturn = GroupTransactionsResponse(
            transactions: secondBatch, hasMore: false, totalCount: nil
        )

        await vm.loadMore()
        #expect(vm.transactions.count == 5)
    }

    @Test func testLoadMoreIncrementsOffsetAfterSuccess() async {
        let mock = MockGroupService()
        mock.groupTransactionsToReturn = GroupTransactionsResponse(
            transactions: Self.makeSampleTransactions(count: 3), hasMore: true, totalCount: nil
        )
        let vm = makeViewModel(groupService: mock)
        await vm.fetchTransactions()

        mock.groupTransactionsToReturn = GroupTransactionsResponse(
            transactions: Self.makeSampleTransactions(count: 2), hasMore: false, totalCount: nil
        )
        await vm.loadMore()

        #expect(mock.lastFetchTransactionsParams?.offset == 20)
    }

    @Test func testLoadMoreDoesNotIncrementOffsetOnFailure() async {
        let mock = MockGroupService()
        mock.groupTransactionsToReturn = GroupTransactionsResponse(
            transactions: Self.makeSampleTransactions(count: 3), hasMore: true, totalCount: nil
        )
        let vm = makeViewModel(groupService: mock)
        await vm.fetchTransactions()

        mock.shouldThrow = true
        await vm.loadMore()

        mock.shouldThrow = false
        mock.groupTransactionsToReturn = GroupTransactionsResponse(
            transactions: [], hasMore: false, totalCount: nil
        )
        await vm.loadMore()

        #expect(mock.lastFetchTransactionsParams?.offset == 20)
    }

    @Test func testLoadMoreDoesNothingWhenNoMore() async {
        let mock = MockGroupService()
        mock.groupTransactionsToReturn = GroupTransactionsResponse(
            transactions: Self.makeSampleTransactions(count: 2), hasMore: false, totalCount: nil
        )
        let vm = makeViewModel(groupService: mock)
        await vm.fetchTransactions()

        await vm.loadMore()
        #expect(vm.transactions.count == 2)
    }

    @Test func testApplyFilterResetsOffsetAndFetches() async {
        let mock = MockGroupService()
        mock.groupTransactionsToReturn = GroupTransactionsResponse(
            transactions: Self.makeSampleTransactions(count: 3), hasMore: true, totalCount: nil
        )
        let vm = makeViewModel(groupService: mock)
        await vm.fetchTransactions()

        mock.groupTransactionsToReturn = GroupTransactionsResponse(
            transactions: Self.makeSampleTransactions(count: 1), hasMore: false, totalCount: nil
        )
        await vm.applyFilter(category: "food", payerId: "payer-1")

        #expect(vm.selectedCategory == "food")
        #expect(vm.selectedPayerId == "payer-1")
        #expect(mock.lastFetchTransactionsParams?.offset == 0)
        #expect(mock.lastFetchTransactionsParams?.category == "food")
        #expect(mock.lastFetchTransactionsParams?.payerId == "payer-1")
    }

    @Test func testClearFiltersResetsAllFiltersAndFetches() async {
        let mock = MockGroupService()
        mock.groupTransactionsToReturn = GroupTransactionsResponse(
            transactions: Self.makeSampleTransactions(count: 1), hasMore: false, totalCount: nil
        )
        let vm = makeViewModel(groupService: mock)
        await vm.applyFilter(category: "food", payerId: "payer-1")

        mock.groupTransactionsToReturn = GroupTransactionsResponse(
            transactions: Self.makeSampleTransactions(count: 3), hasMore: false, totalCount: nil
        )
        await vm.clearFilters()

        #expect(vm.selectedCategory == nil)
        #expect(vm.selectedPayerId == nil)
        #expect(mock.lastFetchTransactionsParams?.category == nil)
        #expect(mock.lastFetchTransactionsParams?.payerId == nil)
    }
}
