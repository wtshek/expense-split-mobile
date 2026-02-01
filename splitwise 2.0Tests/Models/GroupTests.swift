import Testing
import Foundation
@testable import splitwise_2_0

struct GroupTests {

    // MARK: - ProfileResponse

    @Test func profileResponseDecodesFromJSON() throws {
        let json = """
        {"id": "550e8400-e29b-41d4-a716-446655440000", "display_name": "Alice"}
        """.data(using: .utf8)!
        let profile = try JSONDecoder().decode(ProfileResponse.self, from: json)
        #expect(profile.id == UUID(uuidString: "550e8400-e29b-41d4-a716-446655440000"))
        #expect(profile.display_name == "Alice")
    }

    @Test func profileResponseDecodesNilDisplayName() throws {
        let json = """
        {"id": "550e8400-e29b-41d4-a716-446655440000", "display_name": null}
        """.data(using: .utf8)!
        let profile = try JSONDecoder().decode(ProfileResponse.self, from: json)
        #expect(profile.display_name == nil)
    }

    @Test func profileResponseEncodesToJSON() throws {
        let profile = ProfileResponse(
            id: UUID(uuidString: "550e8400-e29b-41d4-a716-446655440000")!,
            display_name: "Bob"
        )
        let data = try JSONEncoder().encode(profile)
        let decoded = try JSONDecoder().decode(ProfileResponse.self, from: data)
        #expect(decoded.id == profile.id)
        #expect(decoded.display_name == profile.display_name)
    }

    // MARK: - GroupResponse

    @Test func groupResponseDecodesFromJSON() throws {
        let json = """
        {"id": "660e8400-e29b-41d4-a716-446655440000", "name": "Roommates", "description": "Monthly bills"}
        """.data(using: .utf8)!
        let group = try JSONDecoder().decode(GroupResponse.self, from: json)
        #expect(group.id == UUID(uuidString: "660e8400-e29b-41d4-a716-446655440000"))
        #expect(group.name == "Roommates")
        #expect(group.description == "Monthly bills")
    }

    @Test func groupResponseDecodesNilDescription() throws {
        let json = """
        {"id": "660e8400-e29b-41d4-a716-446655440000", "name": "Trip"}
        """.data(using: .utf8)!
        let group = try JSONDecoder().decode(GroupResponse.self, from: json)
        #expect(group.description == nil)
    }

    @Test func groupResponseEncodesToJSON() throws {
        let group = GroupResponse(
            id: UUID(uuidString: "660e8400-e29b-41d4-a716-446655440000")!,
            name: "Office",
            description: nil
        )
        let data = try JSONEncoder().encode(group)
        let decoded = try JSONDecoder().decode(GroupResponse.self, from: data)
        #expect(decoded.id == group.id)
        #expect(decoded.name == group.name)
        #expect(decoded.description == nil)
    }

    @Test func groupResponseIsIdentifiableById() {
        let id = UUID()
        let group = GroupResponse(id: id, name: "Test", description: nil)
        #expect(group.id == id)
    }

    @Test func groupResponseEquatableByAllFields() {
        let id = UUID()
        let a = GroupResponse(id: id, name: "A", description: "desc")
        let b = GroupResponse(id: id, name: "A", description: "desc")
        #expect(a == b)
    }

    @Test func groupResponseNotEqualWithDifferentName() {
        let id = UUID()
        let a = GroupResponse(id: id, name: "A", description: nil)
        let b = GroupResponse(id: id, name: "B", description: nil)
        #expect(a != b)
    }

    // MARK: - GroupMemberResponse

    @Test func groupMemberResponseDecodesFromJSON() throws {
        let json = """
        {"user_id": "770e8400-e29b-41d4-a716-446655440000", "profiles": {"id": "770e8400-e29b-41d4-a716-446655440000", "display_name": "Charlie"}}
        """.data(using: .utf8)!
        let member = try JSONDecoder().decode(GroupMemberResponse.self, from: json)
        #expect(member.user_id == UUID(uuidString: "770e8400-e29b-41d4-a716-446655440000"))
        #expect(member.profiles.display_name == "Charlie")
    }

    @Test func groupMemberResponseEncodesToJSON() throws {
        let member = GroupMemberResponse(
            user_id: UUID(uuidString: "770e8400-e29b-41d4-a716-446655440000")!,
            profiles: ProfileResponse(
                id: UUID(uuidString: "770e8400-e29b-41d4-a716-446655440000")!,
                display_name: "Dave"
            )
        )
        let data = try JSONEncoder().encode(member)
        let decoded = try JSONDecoder().decode(GroupMemberResponse.self, from: data)
        #expect(decoded.user_id == member.user_id)
        #expect(decoded.profiles.display_name == "Dave")
    }

    // MARK: - GroupMembershipResponse

    @Test func groupMembershipResponseDecodesFromJSON() throws {
        let json = """
        {"group_id": "660e8400-e29b-41d4-a716-446655440000", "groups": {"id": "660e8400-e29b-41d4-a716-446655440000", "name": "Roommates", "description": null}}
        """.data(using: .utf8)!
        let membership = try JSONDecoder().decode(GroupMembershipResponse.self, from: json)
        #expect(membership.group_id == UUID(uuidString: "660e8400-e29b-41d4-a716-446655440000"))
        #expect(membership.groups.name == "Roommates")
    }
}
