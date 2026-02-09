import Testing
import Foundation
@testable import splitwise_2_0

struct GroupServiceTests {

    @Test func mockServiceDefaultsToNotThrowing() {
        let mock = MockGroupService()
        #expect(mock.shouldThrow == false)
    }

    @Test func mockServiceDefaultsToEmptyResults() {
        let mock = MockGroupService()
        #expect(mock.groupsToReturn.isEmpty)
        #expect(mock.membersToReturn.isEmpty)
    }

    @Test func fetchGroupsReturnsConfiguredGroups() async throws {
        let mock = MockGroupService()
        let group = GroupResponse(
            id: UUID(uuidString: "660e8400-e29b-41d4-a716-446655440000")!,
            name: "Roommates",
            description: nil
        )
        mock.groupsToReturn = [group]

        let result = try await mock.fetchGroups(for: "user-1")

        #expect(result.count == 1)
        #expect(result[0].name == "Roommates")
    }

    @Test func fetchGroupsTracksLastUserId() async throws {
        let mock = MockGroupService()
        _ = try await mock.fetchGroups(for: "user-42")
        #expect(mock.lastFetchGroupsUserId == "user-42")
    }

    @Test func fetchGroupsThrowsWhenConfigured() async {
        let mock = MockGroupService()
        mock.shouldThrow = true

        do {
            _ = try await mock.fetchGroups(for: "user-1")
            #expect(Bool(false), "Expected error to be thrown")
        } catch {
            #expect(error is MockGroupServiceError)
        }
    }

    @Test func fetchMembersReturnsConfiguredMembers() async throws {
        let mock = MockGroupService()
        let member = GroupMemberResponse(
            user_id: UUID(uuidString: "770e8400-e29b-41d4-a716-446655440000")!,
            profiles: ProfileResponse(
                id: UUID(uuidString: "770e8400-e29b-41d4-a716-446655440000")!,
                display_name: "Alice"
            )
        )
        mock.membersToReturn = [member]

        let result = try await mock.fetchMembers(for: "group-1")

        #expect(result.count == 1)
        #expect(result[0].profiles.display_name == "Alice")
    }

    @Test func fetchMembersTracksLastGroupId() async throws {
        let mock = MockGroupService()
        _ = try await mock.fetchMembers(for: "group-99")
        #expect(mock.lastFetchMembersGroupId == "group-99")
    }

    @Test func fetchMembersThrowsWhenConfigured() async {
        let mock = MockGroupService()
        mock.shouldThrow = true

        do {
            _ = try await mock.fetchMembers(for: "group-1")
            #expect(Bool(false), "Expected error to be thrown")
        } catch {
            #expect(error is MockGroupServiceError)
        }
    }

    @Test func fetchGroupsWithBalancesReturnsConfiguredData() async throws {
        let mock = MockGroupService()
        let group = GroupWithBalance(
            id: UUID(), name: "Test", description: nil,
            memberCount: 2, netBalance: 25, currency: "USD"
        )
        mock.groupsWithBalancesToReturn = [group]

        let result = try await mock.fetchGroupsWithBalances(for: "user-1")
        #expect(result.count == 1)
        #expect(result[0].name == "Test")
    }

    @Test func fetchGroupsWithBalancesTracksUserId() async throws {
        let mock = MockGroupService()
        _ = try await mock.fetchGroupsWithBalances(for: "user-42")
        #expect(mock.lastFetchGroupsWithBalancesUserId == "user-42")
    }

    @Test func fetchGroupsWithBalancesThrowsWhenConfigured() async {
        let mock = MockGroupService()
        mock.shouldThrow = true

        do {
            _ = try await mock.fetchGroupsWithBalances(for: "user-1")
            #expect(Bool(false), "Expected error to be thrown")
        } catch {
            #expect(error is MockGroupServiceError)
        }
    }

    @Test func fetchGroupDetailReturnsConfiguredData() async throws {
        let mock = MockGroupService()
        let detail = GroupDetail(
            group: GroupInfo(id: UUID(), name: "Roommates", description: nil, createdAt: nil),
            members: [],
            recentTransactions: [],
            totalBalance: 10
        )
        mock.groupDetailToReturn = detail

        let result = try await mock.fetchGroupDetail(groupId: "group-1", userId: "user-1")
        #expect(result.group.name == "Roommates")
    }

    @Test func fetchGroupDetailTracksParams() async throws {
        let mock = MockGroupService()
        mock.groupDetailToReturn = GroupDetail(
            group: GroupInfo(id: UUID(), name: "Test", description: nil, createdAt: nil),
            members: [], recentTransactions: [], totalBalance: 0
        )

        _ = try await mock.fetchGroupDetail(groupId: "group-99", userId: "user-42")
        #expect(mock.lastFetchGroupDetailParams?.groupId == "group-99")
        #expect(mock.lastFetchGroupDetailParams?.userId == "user-42")
    }

    @Test func fetchGroupTransactionsReturnsConfiguredData() async throws {
        let mock = MockGroupService()
        let response = GroupTransactionsResponse(transactions: [], hasMore: false, totalCount: nil)
        mock.groupTransactionsToReturn = response

        let result = try await mock.fetchGroupTransactions(
            groupId: "group-1", userId: "user-1",
            limit: 20, offset: 0,
            category: nil, payerId: nil, includeTotalCount: false
        )
        #expect(result.transactions.isEmpty)
        #expect(result.hasMore == false)
    }

    @Test func fetchGroupTransactionsTracksFilterParams() async throws {
        let mock = MockGroupService()
        mock.groupTransactionsToReturn = GroupTransactionsResponse(
            transactions: [], hasMore: false, totalCount: nil
        )

        _ = try await mock.fetchGroupTransactions(
            groupId: "group-1", userId: "user-1",
            limit: 10, offset: 20,
            category: "food", payerId: "payer-1", includeTotalCount: true
        )
        #expect(mock.lastFetchTransactionsParams?.groupId == "group-1")
        #expect(mock.lastFetchTransactionsParams?.userId == "user-1")
        #expect(mock.lastFetchTransactionsParams?.limit == 10)
        #expect(mock.lastFetchTransactionsParams?.offset == 20)
        #expect(mock.lastFetchTransactionsParams?.category == "food")
        #expect(mock.lastFetchTransactionsParams?.payerId == "payer-1")
        #expect(mock.lastFetchTransactionsParams?.includeTotalCount == true)
    }
}
