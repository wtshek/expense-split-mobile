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
            p_currency: "USD"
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
            p_currency: "USD"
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
                BatchPersonalExpenseItem(amount: 10.0, category: "Food & Dining", description: "Coffee", date: "2025-03-15", currency: "USD"),
                BatchPersonalExpenseItem(amount: 20.0, category: "Transportation", description: "Uber", date: "2025-03-15", currency: "USD")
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
                BatchSplitExpenseItem(amount: 30.0, category: "Food & Dining", description: "Dinner", split_type: "equal", participants: participants),
                BatchSplitExpenseItem(amount: 15.0, category: "Entertainment", description: "Dessert", split_type: "equal", participants: participants)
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
                BatchPersonalExpenseItem(amount: 10.0, category: "Other", description: "Test", date: "2025-01-01", currency: "USD")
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
            Expense(id: UUID(), amount: 25.0, category: .foodAndDining, description: "Lunch", date: Date(), currency: "USD")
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
}
