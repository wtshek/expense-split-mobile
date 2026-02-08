import SwiftUI
import Combine

@MainActor
class AddExpenseViewModel: ObservableObject {
    let currentUserId: String

    @Published var expenseItems: [ExpenseItem] = [ExpenseItem()]
    @Published var date: Date = Date()
    @Published var selectedGroup: GroupResponse? = nil
    @Published var showCategoryPicker: Bool = false
    @Published var showGroupPicker: Bool = false
    @Published var categoryPickerTargetItemId: UUID? = nil
    @Published var splitPickerTargetItemId: UUID? = nil
    @Published var isSaving: Bool = false
    @Published var errorMessage: String? = nil
    @Published var showError: Bool = false
    @Published var didSave: Bool = false
    @Published var groups: [GroupResponse] = []
    @Published var members: [GroupMemberResponse] = []
    @Published var isLoadingGroups: Bool = false
    @Published var isLoadingMembers: Bool = false
    @Published var categories: [Category] = []
    @Published var isLoadingCategories: Bool = false

    private let expenseService: ExpenseServiceProtocol
    private let groupService: GroupServiceProtocol
    private let categoryService: CategoryServiceProtocol

    init(
        currentUserId: String,
        expenseService: ExpenseServiceProtocol = SupabaseExpenseService(),
        groupService: GroupServiceProtocol = SupabaseGroupService(),
        categoryService: CategoryServiceProtocol = SupabaseCategoryService()
    ) {
        self.currentUserId = currentUserId
        self.expenseService = expenseService
        self.groupService = groupService
        self.categoryService = categoryService
    }

    var isValid: Bool {
        expenseItems.allSatisfy { item in
            guard let value = Double(item.amount), value > 0 else { return false }
            return true
        }
    }

    var isGroupExpense: Bool {
        selectedGroup != nil
    }

    var canRemoveItem: Bool {
        expenseItems.count > 1
    }

    var groupDisplayName: String {
        selectedGroup?.name ?? "None"
    }

    var groupMembers: [String] {
        guard selectedGroup != nil else { return [] }
        let currentId = UUID(uuidString: currentUserId)
        let otherMembers = members
            .filter { $0.user_id != currentId }
            .map { $0.profiles.display_name ?? $0.user_id.uuidString }
        return ["You"] + otherMembers
    }

    func addExpenseItem() {
        expenseItems.append(ExpenseItem())
    }

    func removeExpenseItem(id: UUID) {
        guard expenseItems.count > 1 else { return }
        expenseItems.removeAll { $0.id == id }
    }

    func initializeSplits(for itemId: UUID) {
        guard let index = expenseItems.firstIndex(where: { $0.id == itemId }) else { return }
        guard selectedGroup != nil else {
            expenseItems[index].percentageSplits = [:]
            expenseItems[index].exactSplits = [:]
            return
        }
        var pct: [String: String] = [:]
        var exact: [String: String] = [:]
        for member in members {
            let key = member.user_id.uuidString
            pct[key] = ""
            exact[key] = ""
        }
        expenseItems[index].percentageSplits = pct
        expenseItems[index].exactSplits = exact
    }

    func initializeSplitsForAllItems() {
        for item in expenseItems {
            initializeSplits(for: item.id)
        }
    }

    func fetchGroups() async {
        guard !currentUserId.isEmpty else { return }

        isLoadingGroups = true
        defer { isLoadingGroups = false }

        do {
            groups = try await groupService.fetchGroups(for: currentUserId)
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

    func fetchCategories() async {
        guard !currentUserId.isEmpty else { return }

        isLoadingCategories = true
        defer { isLoadingCategories = false }

        do {
            categories = try await categoryService.fetchCategories(for: currentUserId)
        } catch {
            errorMessage = error.localizedDescription
            showError = true
        }
    }

    func saveExpense() async {
        isSaving = true
        defer { isSaving = false }

        do {
            let isBatch = expenseItems.count > 1

            if isGroupExpense {
                if isBatch {
                    try await saveBatchGroupExpense()
                } else {
                    try await saveSingleGroupExpense()
                }
            } else {
                if isBatch {
                    try await saveBatchPersonalExpense()
                } else {
                    try await saveSinglePersonalExpense()
                }
            }
            didSave = true
        } catch {
            errorMessage = error.localizedDescription
            showError = true
        }
    }

    private func saveSinglePersonalExpense() async throws {
        let item = expenseItems[0]
        let request = PersonalExpenseRequest(
            p_user_id: currentUserId,
            p_amount: Double(item.amount) ?? 0,
            p_category: item.selectedCategory?.displayName ?? "",
            p_description: item.note,
            p_date: formatDate(date),
            p_currency: "USD",
            p_category_id: item.selectedCategory?.id.uuidString
        )
        try await expenseService.addPersonalExpense(request)
    }

    private func saveSingleGroupExpense() async throws {
        let item = expenseItems[0]
        let request = SplitExpenseRequest(
            p_user_id: currentUserId,
            p_amount: Double(item.amount) ?? 0,
            p_category: item.selectedCategory?.displayName ?? "",
            p_description: item.note,
            p_date: formatDate(date),
            p_currency: "USD",
            p_split_type: item.splitMethod.apiName,
            p_participants: buildParticipants(for: item),
            p_group_id: selectedGroup!.id.uuidString
        )
        try await expenseService.addExpenseWithSplit(request)
    }

    private func saveBatchPersonalExpense() async throws {
        let dateStr = formatDate(date)
        let items = expenseItems.map { item in
            BatchPersonalExpenseItem(
                amount: Double(item.amount) ?? 0,
                category: item.selectedCategory?.displayName ?? "",
                description: item.note,
                date: dateStr,
                currency: "USD",
                category_id: item.selectedCategory?.id.uuidString
            )
        }
        let request = BatchPersonalExpenseRequest(
            p_user_id: currentUserId,
            p_expenses: items
        )
        try await expenseService.addPersonalExpensesBatch(request)
    }

    private func saveBatchGroupExpense() async throws {
        let items = expenseItems.map { item in
            BatchSplitExpenseItem(
                amount: Double(item.amount) ?? 0,
                category: item.selectedCategory?.displayName ?? "",
                description: item.note,
                split_type: item.splitMethod.apiName,
                participants: buildParticipants(for: item),
                category_id: item.selectedCategory?.id.uuidString
            )
        }
        let request = BatchSplitExpenseRequest(
            p_user_id: currentUserId,
            p_date: formatDate(date),
            p_currency: "USD",
            p_group_id: selectedGroup!.id.uuidString,
            p_expenses: items
        )
        try await expenseService.addExpensesWithSplitBatch(request)
    }

    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        formatter.timeZone = TimeZone(identifier: "UTC")
        return formatter.string(from: date)
    }

    private func buildParticipants(for item: ExpenseItem) -> [SplitParticipant] {
        guard selectedGroup != nil else { return [] }
        let currentId = UUID(uuidString: currentUserId)
        let memberIds = members
            .filter { $0.user_id != currentId }
            .map { $0.user_id.uuidString }
        let allIds = [currentUserId] + memberIds

        switch item.splitMethod {
        case .equal:
            return allIds.map { userId in
                SplitParticipant(user_id: userId, percentage: nil, amount: nil)
            }
        case .percentage:
            return memberIds.map { userId in
                let pct = Double(item.percentageSplits[userId] ?? "0") ?? 0
                return SplitParticipant(user_id: userId, percentage: pct, amount: nil)
            }
        case .exact:
            return memberIds.map { userId in
                let exactAmount = Double(item.exactSplits[userId] ?? "0") ?? 0
                return SplitParticipant(user_id: userId, percentage: nil, amount: exactAmount)
            }
        }
    }
}
