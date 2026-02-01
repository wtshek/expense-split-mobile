import Testing
import Foundation
@testable import splitwise_2_0

struct GroupServiceTests {

    // MARK: - MockGroupService defaults

    @Test func mockServiceDefaultsToNotThrowing() {
        let mock = MockGroupService()
        #expect(mock.shouldThrow == false)
        #expect(mock.fetchGroupsCallCount == 0)
        #expect(mock.fetchMembersCallCount == 0)
    }

    @Test func mockServiceDefaultsToEmptyResults() {
        let mock = MockGroupService()
        #expect(mock.groupsToReturn.isEmpty)
        #expect(mock.membersToReturn.isEmpty)
    }

    // MARK: - fetchGroups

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

    @Test func fetchGroupsTracksCallCount() async throws {
        let mock = MockGroupService()
        _ = try await mock.fetchGroups(for: "user-1")
        _ = try await mock.fetchGroups(for: "user-2")
        #expect(mock.fetchGroupsCallCount == 2)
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

    // MARK: - fetchMembers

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

    @Test func fetchMembersTracksCallCount() async throws {
        let mock = MockGroupService()
        _ = try await mock.fetchMembers(for: "group-1")
        _ = try await mock.fetchMembers(for: "group-2")
        #expect(mock.fetchMembersCallCount == 2)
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
}
