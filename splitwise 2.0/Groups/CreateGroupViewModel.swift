import Foundation
import Combine

@MainActor
class CreateGroupViewModel: ObservableObject {
    let currentUserId: String

    @Published var name: String = ""
    @Published var description: String = ""
    @Published var isCreating: Bool = false
    @Published var errorMessage: String? = nil
    @Published var showError: Bool = false
    @Published var createdGroupId: String? = nil

    private let groupService: GroupServiceProtocol

    var canCreate: Bool {
        !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    init(currentUserId: String, groupService: GroupServiceProtocol = SupabaseGroupService()) {
        self.currentUserId = currentUserId
        self.groupService = groupService
    }

    func createGroup() async {
        guard canCreate else { return }
        isCreating = true
        defer { isCreating = false }

        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedDescription = description.trimmingCharacters(in: .whitespacesAndNewlines)

        do {
            let group = try await groupService.createGroup(
                name: trimmedName,
                description: trimmedDescription.isEmpty ? nil : trimmedDescription
            )
            createdGroupId = group.id.uuidString
        } catch {
            errorMessage = error.localizedDescription
            showError = true
        }
    }
}
