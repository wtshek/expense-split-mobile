import Foundation
import Supabase

protocol ExpenseServiceProtocol: Sendable {
    func addPersonalExpense(_ request: PersonalExpenseRequest) async throws
    func addExpenseWithSplit(_ request: SplitExpenseRequest) async throws
    func addPersonalExpensesBatch(_ request: BatchPersonalExpenseRequest) async throws
    func addExpensesWithSplitBatch(_ request: BatchSplitExpenseRequest) async throws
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
}
