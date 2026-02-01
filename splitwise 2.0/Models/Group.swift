import Foundation

struct ProfileResponse: Codable, Sendable, Equatable {
    let id: UUID
    let display_name: String?
}

struct GroupResponse: Codable, Sendable, Identifiable, Equatable {
    let id: UUID
    let name: String
    let description: String?
}

struct GroupMemberResponse: Codable, Sendable {
    let user_id: UUID
    let profiles: ProfileResponse
}

struct GroupMembershipResponse: Codable, Sendable {
    let group_id: UUID
    let groups: GroupResponse
}
