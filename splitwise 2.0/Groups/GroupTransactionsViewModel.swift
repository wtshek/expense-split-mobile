import SwiftUI
import Combine

@MainActor
class GroupTransactionsViewModel: ObservableObject {
    let groupId: String
    let currentUserId: String
    let members: [MemberBalance]

    @Published var transactions: [GroupTransaction] = []
    @Published var isLoading: Bool = false
    @Published var isLoadingMore: Bool = false
    @Published var hasMore: Bool = false
    @Published var selectedCategory: String? = nil
    @Published var selectedPayerId: String? = nil
    @Published var errorMessage: String? = nil
    @Published var showError: Bool = false

    private let groupService: GroupServiceProtocol
    private let pageSize = 20
    private var currentOffset = 0

    init(
        groupId: String,
        currentUserId: String,
        members: [MemberBalance],
        groupService: GroupServiceProtocol = SupabaseGroupService()
    ) {
        self.groupId = groupId
        self.currentUserId = currentUserId
        self.members = members
        self.groupService = groupService
    }

    func fetchTransactions() async {
        currentOffset = 0
        isLoading = true
        defer { isLoading = false }
        do {
            let response = try await groupService.fetchGroupTransactions(
                groupId: groupId, userId: currentUserId,
                limit: pageSize, offset: 0,
                category: selectedCategory, payerId: selectedPayerId,
                includeTotalCount: false
            )
            transactions = response.transactions
            hasMore = response.hasMore
        } catch {
            errorMessage = error.localizedDescription
            showError = true
        }
    }

    func loadMore() async {
        guard hasMore, !isLoadingMore else { return }
        isLoadingMore = true
        defer { isLoadingMore = false }

        let nextOffset = currentOffset + pageSize
        do {
            let response = try await groupService.fetchGroupTransactions(
                groupId: groupId, userId: currentUserId,
                limit: pageSize, offset: nextOffset,
                category: selectedCategory, payerId: selectedPayerId,
                includeTotalCount: false
            )
            transactions.append(contentsOf: response.transactions)
            hasMore = response.hasMore
            currentOffset = nextOffset
        } catch {
            errorMessage = error.localizedDescription
            showError = true
        }
    }

    func applyFilter(category: String?, payerId: String?) async {
        selectedCategory = category
        selectedPayerId = payerId
        await fetchTransactions()
    }

    func clearFilters() async {
        selectedCategory = nil
        selectedPayerId = nil
        await fetchTransactions()
    }
}
