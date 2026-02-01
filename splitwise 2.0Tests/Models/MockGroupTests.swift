import Testing
import Foundation
@testable import splitwise_2_0

struct MockGroupTests {

    @Test func groupHasId() {
        let group = MockGroup(id: "1", name: "Roommates", members: ["Alice", "Bob"])
        #expect(group.id == "1")
    }

    @Test func groupHasName() {
        let group = MockGroup(id: "1", name: "Roommates", members: ["Alice", "Bob"])
        #expect(group.name == "Roommates")
    }

    @Test func groupHasMembers() {
        let group = MockGroup(id: "1", name: "Roommates", members: ["Alice", "Bob"])
        #expect(group.members == ["Alice", "Bob"])
    }

    @Test func mockGroupsNotEmpty() {
        #expect(!MockGroup.mockGroups.isEmpty)
    }

    @Test func mockGroupsHaveUniqueIds() {
        let ids = MockGroup.mockGroups.map { $0.id }
        #expect(Set(ids).count == ids.count)
    }

    @Test func mockGroupsHaveMembers() {
        for group in MockGroup.mockGroups {
            #expect(!group.members.isEmpty)
        }
    }

    @Test func groupIsIdentifiable() {
        let group = MockGroup(id: "test", name: "Test", members: [])
        #expect(group.id == "test")
    }
}
