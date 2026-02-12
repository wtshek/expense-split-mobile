import Testing
import Foundation
@testable import splitwise_2_0

struct ExpenseServiceTests {

    @Test func mockServiceTracksAddPersonalExpenseCalls() async throws {
        let mock = MockExpenseService()
        let request = PersonalExpenseRequest(
            p_user_id: "user-1",
            p_amount: 25.0,
            p_category: "Food & Dining",
            p_description: "Lunch",
            p_date: "2025-01-15",
            p_currency: "USD",
            p_category_id: nil
        )
        try await mock.addPersonalExpense(request)

        #expect(mock.addPersonalExpenseCallCount == 1)
        #expect(mock.lastPersonalExpenseRequest?.p_user_id == "user-1")
        #expect(mock.lastPersonalExpenseRequest?.p_amount == 25.0)
        #expect(mock.lastPersonalExpenseRequest?.p_category == "Food & Dining")
    }

    @Test func mockServiceTracksAddExpenseWithSplitCalls() async throws {
        let mock = MockExpenseService()
        let request = SplitExpenseRequest(
            p_user_id: "user-1",
            p_amount: 100.0,
            p_category: "Entertainment",
            p_description: "Movie",
            p_date: "2025-02-20",
            p_currency: "USD",
            p_split_type: "equal",
            p_participants: [
                SplitParticipant(user_id: "user-1", percentage: 50.0, amount: nil),
                SplitParticipant(user_id: "user-2", percentage: 50.0, amount: nil)
            ],
            p_group_id: "group-1"
        )
        try await mock.addExpenseWithSplit(request)

        #expect(mock.addExpenseWithSplitCallCount == 1)
        #expect(mock.lastSplitExpenseRequest?.p_split_type == "equal")
        #expect(mock.lastSplitExpenseRequest?.p_participants.count == 2)
    }

    @Test func mockServiceThrowsWhenConfigured() async {
        let mock = MockExpenseService()
        mock.shouldThrow = true
        let request = PersonalExpenseRequest(
            p_user_id: "user-1",
            p_amount: 10.0,
            p_category: "Other",
            p_description: "Test",
            p_date: "2025-01-01",
            p_currency: "USD",
            p_category_id: nil
        )

        do {
            try await mock.addPersonalExpense(request)
            #expect(Bool(false), "Expected error to be thrown")
        } catch {
            #expect(error is MockExpenseServiceError)
        }
    }

    @Test func mockServiceDefaultsToNotThrowing() async throws {
        let mock = MockExpenseService()
        #expect(mock.shouldThrow == false)
        #expect(mock.addPersonalExpenseCallCount == 0)
        #expect(mock.addExpenseWithSplitCallCount == 0)
        #expect(mock.lastPersonalExpenseRequest == nil)
        #expect(mock.lastSplitExpenseRequest == nil)
    }

    @Test func mockServiceTracksAddPersonalExpensesBatchCalls() async throws {
        let mock = MockExpenseService()
        let request = BatchPersonalExpenseRequest(
            p_user_id: "user-1",
            p_expenses: [
                BatchPersonalExpenseItem(amount: 10.0, category: "Food & Dining", description: "Coffee", date: "2025-03-15", currency: "USD", category_id: nil),
                BatchPersonalExpenseItem(amount: 20.0, category: "Transportation", description: "Uber", date: "2025-03-15", currency: "USD", category_id: nil)
            ]
        )
        try await mock.addPersonalExpensesBatch(request)

        #expect(mock.addPersonalExpensesBatchCallCount == 1)
        #expect(mock.lastBatchPersonalExpenseRequest?.p_user_id == "user-1")
        #expect(mock.lastBatchPersonalExpenseRequest?.p_expenses.count == 2)
    }

    @Test func mockServiceTracksAddExpensesWithSplitBatchCalls() async throws {
        let mock = MockExpenseService()
        let participants = [
            SplitParticipant(user_id: "user-1", percentage: nil, amount: nil),
            SplitParticipant(user_id: "user-2", percentage: nil, amount: nil)
        ]
        let request = BatchSplitExpenseRequest(
            p_user_id: "user-1",
            p_date: "2025-03-15",
            p_currency: "USD",
            p_group_id: "group-1",
            p_expenses: [
                BatchSplitExpenseItem(amount: 30.0, category: "Food & Dining", description: "Dinner", split_type: "equal", participants: participants, category_id: nil),
                BatchSplitExpenseItem(amount: 15.0, category: "Entertainment", description: "Dessert", split_type: "equal", participants: participants, category_id: nil)
            ]
        )
        try await mock.addExpensesWithSplitBatch(request)

        #expect(mock.addExpensesWithSplitBatchCallCount == 1)
        #expect(mock.lastBatchSplitExpenseRequest?.p_user_id == "user-1")
        #expect(mock.lastBatchSplitExpenseRequest?.p_expenses.count == 2)
        #expect(mock.lastBatchSplitExpenseRequest?.p_expenses[0].split_type == "equal")
    }

    @Test func mockServiceBatchMethodsThrowWhenConfigured() async {
        let mock = MockExpenseService()
        mock.shouldThrow = true
        let request = BatchPersonalExpenseRequest(
            p_user_id: "user-1",
            p_expenses: [
                BatchPersonalExpenseItem(amount: 10.0, category: "Other", description: "Test", date: "2025-01-01", currency: "USD", category_id: nil)
            ]
        )

        do {
            try await mock.addPersonalExpensesBatch(request)
            #expect(Bool(false), "Expected error to be thrown")
        } catch {
            #expect(error is MockExpenseServiceError)
        }
    }

    @Test func mockServiceBatchDefaultsAreZero() {
        let mock = MockExpenseService()
        #expect(mock.addPersonalExpensesBatchCallCount == 0)
        #expect(mock.addExpensesWithSplitBatchCallCount == 0)
        #expect(mock.lastBatchPersonalExpenseRequest == nil)
        #expect(mock.lastBatchSplitExpenseRequest == nil)
    }

    @Test func mockServiceDefaultsToEmptyExpenses() {
        let mock = MockExpenseService()
        #expect(mock.expensesToReturn.isEmpty)
    }

    @Test func fetchExpensesReturnsConfiguredExpenses() async throws {
        let mock = MockExpenseService()
        let testExpenses = [
            Expense(id: UUID(), amount: 25.0, category: nil, description: "Lunch", date: Date(), currency: "USD")
        ]
        mock.expensesToReturn = testExpenses

        let result = try await mock.fetchExpenses(for: "test-user-id")

        #expect(result.count == 1)
        #expect(result[0].amount == 25.0)
    }

    @Test func fetchExpensesTracksUserId() async throws {
        let mock = MockExpenseService()
        let userId = "user-123"

        _ = try await mock.fetchExpenses(for: userId)

        #expect(mock.lastFetchExpensesUserId == userId)
    }

    @Test func fetchExpensesIncrementsCallCount() async throws {
        let mock = MockExpenseService()

        _ = try await mock.fetchExpenses(for: "test-user")

        #expect(mock.fetchExpensesCallCount == 1)
    }

    @Test func fetchExpensesThrowsWhenConfigured() async {
        let mock = MockExpenseService()
        mock.shouldThrow = true

        do {
            _ = try await mock.fetchExpenses(for: "test-user")
            #expect(Bool(false), "Expected error to be thrown")
        } catch {
            #expect(error is MockExpenseServiceError)
        }
    }

    private static let testExpenseId = UUID(uuidString: "aa000000-0000-0000-0000-000000000001")!

    private static let testExpenseDetail = ExpenseDetail(
        expense: ExpenseDetailData(
            id: testExpenseId,
            paid_by: UUID(),
            amount: 50.0,
            currency: "USD",
            category: "Food & Dining",
            description: "Lunch",
            date: "2026-02-08",
            split_type: "equal",
            group_id: nil
        ),
        splits: [
            ExpenseSplitDetail(
                user_id: UUID(),
                display_name: "Alice",
                amount: 25.0,
                percentage: nil,
                is_settled: false
            )
        ]
    )

    @Test func fetchExpenseDetailsReturnsConfiguredData() async throws {
        let mock = MockExpenseService()
        mock.expenseDetailToReturn = Self.testExpenseDetail

        let result = try await mock.fetchExpenseDetails(expenseId: Self.testExpenseId.uuidString)

        #expect(result.expense.id == Self.testExpenseId)
        #expect(result.splits.count == 1)
    }

    @Test func fetchExpenseDetailsTracksCallCount() async throws {
        let mock = MockExpenseService()
        mock.expenseDetailToReturn = Self.testExpenseDetail

        _ = try await mock.fetchExpenseDetails(expenseId: "any")
        #expect(mock.fetchExpenseDetailsCallCount == 1)

        _ = try await mock.fetchExpenseDetails(expenseId: "any")
        #expect(mock.fetchExpenseDetailsCallCount == 2)
    }

    @Test func fetchExpenseDetailsThrowsWhenConfigured() async {
        let mock = MockExpenseService()
        mock.shouldThrow = true

        await #expect(throws: MockExpenseServiceError.self) {
            try await mock.fetchExpenseDetails(expenseId: "any")
        }
    }

    @Test func updateExpenseTracksCallCountAndRequest() async throws {
        let mock = MockExpenseService()
        let request = UpdateExpenseRequest(
            p_expense_id: Self.testExpenseId.uuidString,
            p_amount: 55.0,
            p_category: "Food & Dining",
            p_description: "Updated lunch",
            p_date: "2026-02-08",
            p_currency: "USD",
            p_split_type: nil,
            p_participants: nil,
            p_group_id: nil
        )

        try await mock.updateExpense(request)

        #expect(mock.updateExpenseCallCount == 1)
        #expect(mock.lastUpdateExpenseRequest?.p_expense_id == Self.testExpenseId.uuidString)
    }

    @Test func updateExpenseThrowsWhenConfigured() async {
        let mock = MockExpenseService()
        mock.shouldThrow = true

        let request = UpdateExpenseRequest(
            p_expense_id: "any",
            p_amount: 10.0,
            p_category: "Other",
            p_description: "Test",
            p_date: "2026-01-01",
            p_currency: "USD",
            p_split_type: nil,
            p_participants: nil,
            p_group_id: nil
        )

        await #expect(throws: MockExpenseServiceError.self) {
            try await mock.updateExpense(request)
        }
    }

    @Test func deleteExpenseTracksCallCountAndRequest() async throws {
        let mock = MockExpenseService()
        let request = DeleteExpenseRequest(p_expense_id: Self.testExpenseId.uuidString)

        try await mock.deleteExpense(request)

        #expect(mock.deleteExpenseCallCount == 1)
        #expect(mock.lastDeleteExpenseRequest?.p_expense_id == Self.testExpenseId.uuidString)
    }

    @Test func deleteExpenseThrowsWhenConfigured() async {
        let mock = MockExpenseService()
        mock.shouldThrow = true

        let request = DeleteExpenseRequest(p_expense_id: "any")

        await #expect(throws: MockExpenseServiceError.self) {
            try await mock.deleteExpense(request)
        }
    }
}
