import Foundation
import Supabase

protocol ExpenseServiceProtocol: Sendable {
    func addPersonalExpense(_ request: PersonalExpenseRequest) async throws
    func addExpenseWithSplit(_ request: SplitExpenseRequest) async throws
    func addPersonalExpensesBatch(_ request: BatchPersonalExpenseRequest) async throws
    func addExpensesWithSplitBatch(_ request: BatchSplitExpenseRequest) async throws
    func fetchExpenses(for userId: String) async throws -> [Expense]
    func fetchExpenseDetails(expenseId: String) async throws -> ExpenseDetail
    func updateExpense(_ request: UpdateExpenseRequest) async throws
    func deleteExpense(_ request: DeleteExpenseRequest) async throws
}

struct ExpenseResponse: Codable {
    let id: UUID
    let paid_by: UUID
    let amount: Double
    let currency: String?
    let category: String?
    let description: String?
    let date: String?
    let category_id: UUID?
    let categories: CategoryResponse?

    func toExpense() -> Expense {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd"
        let parsedDate = date.flatMap { dateFormatter.date(from: $0) } ?? Date()

        return Expense(
            id: id,
            amount: amount,
            category: categories?.toCategory(),
            description: description ?? "",
            date: parsedDate,
            currency: currency ?? "USD"
        )
    }
}

struct SupabaseExpenseService: ExpenseServiceProtocol {
    func addPersonalExpense(_ request: PersonalExpenseRequest) async throws {
        try await supabase.rpc("add_personal_expense", params: request).execute()
    }

    func addExpenseWithSplit(_ request: SplitExpenseRequest) async throws {
        try await supabase.rpc("add_expense_with_split", params: request).execute()
    }

    func addPersonalExpensesBatch(_ request: BatchPersonalExpenseRequest) async throws {
        try await supabase.rpc("add_personal_expenses_batch", params: request).execute()
    }

    func addExpensesWithSplitBatch(_ request: BatchSplitExpenseRequest) async throws {
        try await supabase.rpc("add_expenses_with_split_batch", params: request).execute()
    }

    func fetchExpenses(for userId: String) async throws -> [Expense] {
        let responses: [ExpenseResponse] = try await supabase
            .from("expenses")
            .select("*, categories(*)")
            .eq("paid_by", value: userId)
            .order("date", ascending: false)
            .execute()
            .value
        return responses.map { $0.toExpense() }
    }

    func fetchExpenseDetails(expenseId: String) async throws -> ExpenseDetail {
        let result: ExpenseDetail = try await supabase
            .rpc("get_expense_details", params: ["p_expense_id": expenseId])
            .execute()
            .value
        return result
    }

    func updateExpense(_ request: UpdateExpenseRequest) async throws {
        try await supabase.rpc("update_expense", params: request).execute()
    }

    func deleteExpense(_ request: DeleteExpenseRequest) async throws {
        try await supabase.rpc("delete_expense", params: request).execute()
    }
}

enum MockExpenseServiceError: Error {
    case forced
}

final class MockExpenseService: ExpenseServiceProtocol, @unchecked Sendable {
    var shouldThrow = false
    var addPersonalExpenseCallCount = 0
    var addExpenseWithSplitCallCount = 0
    var lastPersonalExpenseRequest: PersonalExpenseRequest?
    var lastSplitExpenseRequest: SplitExpenseRequest?

    var expensesToReturn: [Expense] = []
    var fetchExpensesCallCount = 0
    var lastFetchExpensesUserId: String?

    var expenseDetailToReturn: ExpenseDetail?
    var fetchExpenseDetailsCallCount = 0
    var updateExpenseCallCount = 0
    var lastUpdateExpenseRequest: UpdateExpenseRequest?
    var deleteExpenseCallCount = 0
    var lastDeleteExpenseRequest: DeleteExpenseRequest?

    func addPersonalExpense(_ request: PersonalExpenseRequest) async throws {
        if shouldThrow { throw MockExpenseServiceError.forced }
        addPersonalExpenseCallCount += 1
        lastPersonalExpenseRequest = request
    }

    func addExpenseWithSplit(_ request: SplitExpenseRequest) async throws {
        if shouldThrow { throw MockExpenseServiceError.forced }
        addExpenseWithSplitCallCount += 1
        lastSplitExpenseRequest = request
    }

    var addPersonalExpensesBatchCallCount = 0
    var addExpensesWithSplitBatchCallCount = 0
    var lastBatchPersonalExpenseRequest: BatchPersonalExpenseRequest?
    var lastBatchSplitExpenseRequest: BatchSplitExpenseRequest?

    func addPersonalExpensesBatch(_ request: BatchPersonalExpenseRequest) async throws {
        if shouldThrow { throw MockExpenseServiceError.forced }
        addPersonalExpensesBatchCallCount += 1
        lastBatchPersonalExpenseRequest = request
    }

    func addExpensesWithSplitBatch(_ request: BatchSplitExpenseRequest) async throws {
        if shouldThrow { throw MockExpenseServiceError.forced }
        addExpensesWithSplitBatchCallCount += 1
        lastBatchSplitExpenseRequest = request
    }

    func fetchExpenses(for userId: String) async throws -> [Expense] {
        if shouldThrow { throw MockExpenseServiceError.forced }
        fetchExpensesCallCount += 1
        lastFetchExpensesUserId = userId
        return expensesToReturn
    }

    func fetchExpenseDetails(expenseId: String) async throws -> ExpenseDetail {
        if shouldThrow { throw MockExpenseServiceError.forced }
        fetchExpenseDetailsCallCount += 1
        return expenseDetailToReturn!
    }

    func updateExpense(_ request: UpdateExpenseRequest) async throws {
        if shouldThrow { throw MockExpenseServiceError.forced }
        updateExpenseCallCount += 1
        lastUpdateExpenseRequest = request
    }

    func deleteExpense(_ request: DeleteExpenseRequest) async throws {
        if shouldThrow { throw MockExpenseServiceError.forced }
        deleteExpenseCallCount += 1
        lastDeleteExpenseRequest = request
    }
}
