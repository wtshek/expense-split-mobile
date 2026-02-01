import Foundation

struct MockGroup: Identifiable, Hashable {
    let id: String
    let name: String
    let members: [String]

    static let mockGroups: [MockGroup] = [
        MockGroup(id: "1", name: "Roommates", members: ["Alice", "Bob", "Charlie"]),
        MockGroup(id: "2", name: "Trip to Japan", members: ["Alice", "David", "Eve"]),
        MockGroup(id: "3", name: "Office Lunch", members: ["Bob", "Charlie", "Frank", "Grace"]),
        MockGroup(id: "4", name: "Family", members: ["Mom", "Dad", "Sibling"])
    ]
}
