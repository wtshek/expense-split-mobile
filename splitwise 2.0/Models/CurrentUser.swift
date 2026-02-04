import Foundation

struct CurrentUser: Equatable, Sendable {
    let id: UUID
    let email: String?

    var idString: String {
        id.uuidString
    }
}
