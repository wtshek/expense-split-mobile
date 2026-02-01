import SwiftUI
import Combine

@MainActor
class AddExpenseViewModel: ObservableObject {
    static let currentUserId = "b2c3d4e5-f6a7-8901-bcde-f12345678901"

    @Published var expenseName: String = ""
    @Published var amount: String = ""
    @Published var date: Date = Date()
    @Published var selectedCategory: ExpenseCategory = .other
    @Published var selectedGroup: GroupResponse? = nil
    @Published var splitMethod: SplitMethod = .equal
    @Published var note: String = ""
    @Published var showCategoryPicker: Bool = false
    @Published var showGroupPicker: Bool = false
    @Published var showSplitDetails: Bool = false
    @Published var percentageSplits: [String: String] = [:]
    @Published var exactSplits: [String: String] = [:]
    @Published var isSaving: Bool = false
    @Published var errorMessage: String? = nil
    @Published var showError: Bool = false
    @Published var didSave: Bool = false
    @Published var groups: [GroupResponse] = []
    @Published var members: [GroupMemberResponse] = []
    @Published var isLoadingGroups: Bool = false
    @Published var isLoadingMembers: Bool = false

    private let expenseService: ExpenseServiceProtocol
    private let groupService: GroupServiceProtocol

    init(
        expenseService: ExpenseServiceProtocol = SupabaseExpenseService(),
        groupService: GroupServiceProtocol = SupabaseGroupService()
    ) {
        self.expenseService = expenseService
        self.groupService = groupService
    }

    var isValid: Bool {
        guard !expenseName.trimmingCharacters(in: .whitespaces).isEmpty else { return false }
        guard let value = Double(amount), value > 0 else { return false }
        return true
    }

    var isGroupExpense: Bool {
        selectedGroup != nil
    }

    var categoryDisplayName: String {
        selectedCategory.displayName
    }

    var groupDisplayName: String {
        selectedGroup?.name ?? "None"
    }

    var groupMembers: [String] {
        guard selectedGroup != nil else { return [] }
        let currentId = UUID(uuidString: Self.currentUserId)
        let otherMembers = members
            .filter { $0.user_id != currentId }
            .map { $0.profiles.display_name ?? $0.user_id.uuidString }
        return ["You"] + otherMembers
    }

    func initializeSplits() {
        guard selectedGroup != nil else {
            percentageSplits = [:]
            exactSplits = [:]
            return
        }
        var pct: [String: String] = [:]
        var exact: [String: String] = [:]
        for member in members {
            let key = member.user_id.uuidString
            pct[key] = ""
            exact[key] = ""
        }
        percentageSplits = pct
        exactSplits = exact
    }

    func fetchGroups() async {
        isLoadingGroups = true
        defer { isLoadingGroups = false }

        do {
            groups = try await groupService.fetchGroups(for: Self.currentUserId)
        } catch {
            errorMessage = error.localizedDescription
            showError = true
        }
    }

    func fetchMembers(for groupId: String) async {
        isLoadingMembers = true
        defer { isLoadingMembers = false }

        do {
            members = try await groupService.fetchMembers(for: groupId)
        } catch {
            errorMessage = error.localizedDescription
            showError = true
        }
    }

    func saveExpense() async {
        isSaving = true
        defer { isSaving = false }

        do {
            if isGroupExpense {
                let request = SplitExpenseRequest(
                    p_user_id: Self.currentUserId,
                    p_amount: Double(amount) ?? 0,
                    p_category: selectedCategory.apiName,
                    p_description: expenseName,
                    p_date: formatDate(date),
                    p_currency: "USD",
                    p_split_type: splitMethod.apiName,
                    p_participants: buildParticipants(),
                    p_group_id: selectedGroup!.id.uuidString
                )
                try await expenseService.addExpenseWithSplit(request)
            } else {
                let request = PersonalExpenseRequest(
                    p_user_id: Self.currentUserId,
                    p_amount: Double(amount) ?? 0,
                    p_category: selectedCategory.apiName,
                    p_description: expenseName,
                    p_date: formatDate(date),
                    p_currency: "USD"
                )
                try await expenseService.addPersonalExpense(request)
            }
            didSave = true
        } catch {
            errorMessage = error.localizedDescription
            showError = true
        }
    }

    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        formatter.timeZone = TimeZone(identifier: "UTC")
        return formatter.string(from: date)
    }

    private func buildParticipants() -> [SplitParticipant] {
        guard selectedGroup != nil else { return [] }
        let currentId = UUID(uuidString: Self.currentUserId)
        let memberIds = members
            .filter { $0.user_id != currentId }
            .map { $0.user_id.uuidString }
        let allIds = [Self.currentUserId] + memberIds

        switch splitMethod {
        case .equal:
            return allIds.map { userId in
                SplitParticipant(user_id: userId, percentage: nil, amount: nil)
            }
        case .percentage:
            return memberIds.map { userId in
                let pct = Double(percentageSplits[userId] ?? "0") ?? 0
                return SplitParticipant(user_id: userId, percentage: pct, amount: nil)
            }
        case .exact:
            return memberIds.map { userId in
                let exactAmount = Double(exactSplits[userId] ?? "0") ?? 0
                return SplitParticipant(user_id: userId, percentage: nil, amount: exactAmount)
            }
        }
    }
}
