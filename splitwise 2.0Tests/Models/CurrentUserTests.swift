import Testing
import Foundation
@testable import splitwise_2_0

struct CurrentUserTests {

    @Test func idStringReturnsUUIDString() {
        let uuid = UUID(uuidString: "550e8400-e29b-41d4-a716-446655440000")!
        let user = CurrentUser(id: uuid, email: "test@example.com")
        #expect(user.idString == "550E8400-E29B-41D4-A716-446655440000")
    }

    @Test func idStringWorksWithNilEmail() {
        let uuid = UUID(uuidString: "660e8400-e29b-41d4-a716-446655440001")!
        let user = CurrentUser(id: uuid, email: nil)
        #expect(user.idString == "660E8400-E29B-41D4-A716-446655440001")
    }

    @Test func equatableWithSameValues() {
        let uuid = UUID(uuidString: "770e8400-e29b-41d4-a716-446655440002")!
        let userA = CurrentUser(id: uuid, email: "same@example.com")
        let userB = CurrentUser(id: uuid, email: "same@example.com")
        #expect(userA == userB)
    }

    @Test func notEqualWithDifferentId() {
        let userA = CurrentUser(id: UUID(), email: "test@example.com")
        let userB = CurrentUser(id: UUID(), email: "test@example.com")
        #expect(userA != userB)
    }

    @Test func notEqualWithDifferentEmail() {
        let uuid = UUID()
        let userA = CurrentUser(id: uuid, email: "a@example.com")
        let userB = CurrentUser(id: uuid, email: "b@example.com")
        #expect(userA != userB)
    }

    @Test func equatableWithBothNilEmails() {
        let uuid = UUID()
        let userA = CurrentUser(id: uuid, email: nil)
        let userB = CurrentUser(id: uuid, email: nil)
        #expect(userA == userB)
    }
}
