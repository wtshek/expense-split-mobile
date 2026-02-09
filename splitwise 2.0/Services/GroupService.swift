import Foundation
import Supabase

protocol GroupServiceProtocol: Sendable {
    func fetchGroups(for userId: String) async throws -> [GroupResponse]
    func createGroup(name: String, description: String?) async throws -> GroupResponse
    func fetchMembers(for groupId: String) async throws -> [GroupMemberResponse]
    func fetchGroupsWithBalances(for userId: String) async throws -> [GroupWithBalance]
    func fetchGroupDetail(groupId: String, userId: String) async throws -> GroupDetail
    func fetchGroupTransactions(groupId: String, userId: String, limit: Int, offset: Int, category: String?, payerId: String?, includeTotalCount: Bool) async throws -> GroupTransactionsResponse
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

    func createGroup(name: String, description: String?) async throws -> GroupResponse {
        let params = CreateGroupRPCParams(
            p_name: name,
            p_description: description
        )
        let result: GroupResponse = try await supabase
            .rpc("create_group", params: params)
            .execute()
            .value
        return result
    }

    func fetchGroupsWithBalances(for userId: String) async throws -> [GroupWithBalance] {
        let result: [GroupWithBalance] = try await supabase
            .rpc("get_group_list_with_balances", params: ["p_user_id": userId])
            .execute()
            .value
        return result
    }

    func fetchGroupDetail(groupId: String, userId: String) async throws -> GroupDetail {
        let result: GroupDetail = try await supabase
            .rpc("get_group_detail", params: [
                "p_group_id": groupId,
                "p_user_id": userId
            ])
            .execute()
            .value
        return result
    }

    func fetchGroupTransactions(groupId: String, userId: String, limit: Int, offset: Int, category: String?, payerId: String?, includeTotalCount: Bool) async throws -> GroupTransactionsResponse {
        let params = GroupTransactionsRPCParams(
            p_group_id: groupId,
            p_user_id: userId,
            p_limit: limit,
            p_offset: offset,
            p_category: category,
            p_payer_id: payerId,
            p_include_total_count: includeTotalCount
        )
        let result: GroupTransactionsResponse = try await supabase
            .rpc("get_group_transactions", params: params)
            .execute()
            .value
        return result
    }
}

nonisolated struct GroupTransactionsRPCParams: Codable, Sendable {
    let p_group_id: String
    let p_user_id: String
    let p_limit: Int
    let p_offset: Int
    let p_category: String?
    let p_payer_id: String?
    let p_include_total_count: Bool
}

nonisolated struct CreateGroupRPCParams: Codable, Sendable {
    let p_name: String
    let p_description: String?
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
    var createGroupCallCount = 0
    var lastCreateGroupParams: (name: String, description: String?)?
    var groupToReturn: GroupResponse?

    var groupsWithBalancesToReturn: [GroupWithBalance] = []
    var groupDetailToReturn: GroupDetail?
    var groupTransactionsToReturn: GroupTransactionsResponse?
    var lastFetchGroupsWithBalancesUserId: String?
    var lastFetchGroupDetailParams: (groupId: String, userId: String)?
    var lastFetchTransactionsParams: (groupId: String, userId: String, limit: Int, offset: Int, category: String?, payerId: String?, includeTotalCount: Bool)?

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

    func createGroup(name: String, description: String?) async throws -> GroupResponse {
        if shouldThrow { throw MockGroupServiceError.forced }
        createGroupCallCount += 1
        lastCreateGroupParams = (name, description)
        return groupToReturn!
    }

    func fetchGroupsWithBalances(for userId: String) async throws -> [GroupWithBalance] {
        if shouldThrow { throw MockGroupServiceError.forced }
        lastFetchGroupsWithBalancesUserId = userId
        return groupsWithBalancesToReturn
    }

    func fetchGroupDetail(groupId: String, userId: String) async throws -> GroupDetail {
        if shouldThrow { throw MockGroupServiceError.forced }
        lastFetchGroupDetailParams = (groupId, userId)
        return groupDetailToReturn!
    }

    func fetchGroupTransactions(groupId: String, userId: String, limit: Int, offset: Int, category: String?, payerId: String?, includeTotalCount: Bool) async throws -> GroupTransactionsResponse {
        if shouldThrow { throw MockGroupServiceError.forced }
        lastFetchTransactionsParams = (groupId, userId, limit, offset, category, payerId, includeTotalCount)
        return groupTransactionsToReturn!
    }
}
