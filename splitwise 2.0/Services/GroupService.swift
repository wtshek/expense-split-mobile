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

        return memberships.map(\.groups)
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
    var lastFetchGroupsUserId: String?
    var lastFetchMembersGroupId: String?

    func fetchGroups(for userId: String) async throws -> [GroupResponse] {
        if shouldThrow { throw MockGroupServiceError.forced }
        lastFetchGroupsUserId = userId
        return groupsToReturn
    }

    func fetchMembers(for groupId: String) async throws -> [GroupMemberResponse] {
        if shouldThrow { throw MockGroupServiceError.forced }
        lastFetchMembersGroupId = groupId
        return membersToReturn
    }
}
