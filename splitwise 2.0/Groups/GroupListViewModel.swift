import SwiftUI
import Combine

@MainActor
class GroupListViewModel: ObservableObject {
    let currentUserId: String

    @Published var groups: [GroupWithBalance] = []
    @Published var isLoading: Bool = false
    @Published var hasLoaded: Bool = false
    @Published var errorMessage: String? = nil
    @Published var showError: Bool = false

    private let groupService: GroupServiceProtocol

    init(currentUserId: String, groupService: GroupServiceProtocol = SupabaseGroupService()) {
        self.currentUserId = currentUserId
        self.groupService = groupService
    }

    func fetchGroups() async {
        guard !currentUserId.isEmpty else { return }
        isLoading = true
        defer {
            isLoading = false
            hasLoaded = true
        }
        do {
            groups = try await groupService.fetchGroupsWithBalances(for: currentUserId)
            print("fetchGroups: Loaded \(groups.count) groups for userId: \(currentUserId)")
        } catch {
            print("fetchGroups error: \(error)")
            errorMessage = error.localizedDescription
            showError = true
        }
    }

    var totalOwedToYou: Decimal {
        groups.filter { $0.netBalance > 0 }.reduce(Decimal.zero) { $0 + $1.netBalance }
    }

    var totalYouOwe: Decimal {
        groups.filter { $0.netBalance < 0 }.reduce(Decimal.zero) { $0 + $1.netBalance }
    }

    var overallBalance: Decimal {
        totalOwedToYou + totalYouOwe
    }
}
