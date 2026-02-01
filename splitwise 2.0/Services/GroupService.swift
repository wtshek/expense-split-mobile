import Foundation
import Supabase

protocol GroupServiceProtocol: Sendable {
    func fetchGroups(for userId: String) async throws -> [GroupResponse]
    func fetchMembers(for groupId: String) async throws -> [GroupMemberResponse]
}

struct SupabaseGroupService: GroupServiceProtocol {
    func fetchGroups(for userId: String) async throws -> [GroupResponse] {
        let memberships: [GroupMembershipResponse] = try await supabase
            .from("group_members")
            .select("group_id, groups(*)")
            .eq("user_id", value: userId)
            .execute()
            .value

        let memberGroups = memberships.map(\.groups)

        let createdGroups: [GroupResponse] = try await supabase
            .from("groups")
            .select("id, name, description")
            .eq("created_by", value: userId)
            .execute()
            .value

        var seen = Set<UUID>()
        var result: [GroupResponse] = []
        for group in memberGroups + createdGroups {
            if seen.insert(group.id).inserted {
                result.append(group)
            }
        }
        return result
    }

    func fetchMembers(for groupId: String) async throws -> [GroupMemberResponse] {
        try await supabase
            .from("group_members")
            .select("user_id, profiles(id, display_name)")
            .eq("group_id", value: groupId)
            .execute()
            .value
    }
}

enum MockGroupServiceError: Error {
    case forced
}

final class MockGroupService: GroupServiceProtocol, @unchecked Sendable {
    var shouldThrow = false
    var groupsToReturn: [GroupResponse] = []
    var membersToReturn: [GroupMemberResponse] = []
    var fetchGroupsCallCount = 0
    var fetchMembersCallCount = 0
    var lastFetchGroupsUserId: String?
    var lastFetchMembersGroupId: String?

    func fetchGroups(for userId: String) async throws -> [GroupResponse] {
        if shouldThrow { throw MockGroupServiceError.forced }
        fetchGroupsCallCount += 1
        lastFetchGroupsUserId = userId
        return groupsToReturn
    }

    func fetchMembers(for groupId: String) async throws -> [GroupMemberResponse] {
        if shouldThrow { throw MockGroupServiceError.forced }
        fetchMembersCallCount += 1
        lastFetchMembersGroupId = groupId
        return membersToReturn
    }
}
