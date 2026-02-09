import SwiftUI
import Combine

@MainActor
class GroupDetailViewModel: ObservableObject {
    let groupId: String
    let currentUserId: String

    @Published var groupDetail: GroupDetail? = nil
    @Published var isLoading: Bool = false
    @Published var errorMessage: String? = nil
    @Published var showError: Bool = false

    private let groupService: GroupServiceProtocol

    init(groupId: String, currentUserId: String, groupService: GroupServiceProtocol = SupabaseGroupService()) {
        self.groupId = groupId
        self.currentUserId = currentUserId
        self.groupService = groupService
    }

    func fetchGroupDetail() async {
        isLoading = true
        defer { isLoading = false }
        do {
            groupDetail = try await groupService.fetchGroupDetail(groupId: groupId, userId: currentUserId)
        } catch {
            errorMessage = error.localizedDescription
            showError = true
        }
    }

    var groupName: String {
        groupDetail?.group.name ?? ""
    }

    var membersWhoOweYou: [MemberBalance] {
        groupDetail?.members.filter { $0.balanceWithUser > 0 } ?? []
    }

    var membersYouOwe: [MemberBalance] {
        groupDetail?.members.filter { $0.balanceWithUser < 0 } ?? []
    }

    var settledMembers: [MemberBalance] {
        groupDetail?.members.filter { $0.balanceWithUser == Decimal.zero } ?? []
    }
}
