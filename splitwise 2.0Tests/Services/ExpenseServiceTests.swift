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
            ]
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
}
