import Testing
import Foundation
@testable import splitwise_2_0

struct MockExpenseDataTests {

    @Test func expensesIsNotEmpty() {
        #expect(!MockExpenseData.expenses.isEmpty)
    }

    @Test func hasAtLeastTenExpenses() {
        #expect(MockExpenseData.expenses.count >= 10)
    }

    @Test func allAmountsArePositive() {
        for expense in MockExpenseData.expenses {
            #expect(expense.amount > 0, "Expense '\(expense.description)' has non-positive amount")
        }
    }

    @Test func allDescriptionsAreNonEmpty() {
        for expense in MockExpenseData.expenses {
            #expect(!expense.description.isEmpty, "Expense has empty description")
        }
    }

    @Test func allCurrenciesAreNonEmpty() {
        for expense in MockExpenseData.expenses {
            #expect(!expense.currency.isEmpty, "Expense '\(expense.description)' has empty currency")
        }
    }

    @Test func allIdsAreUnique() {
        let ids = MockExpenseData.expenses.map { $0.id }
        let uniqueIds = Set(ids)
        #expect(ids.count == uniqueIds.count)
    }

    @Test func containsMultipleCategories() {
        let categoryNames = Set(MockExpenseData.expenses.compactMap { $0.category?.displayName })
        #expect(categoryNames.count >= 3, "Expected at least 3 different categories")
    }

    @Test func containsMultipleDates() {
        let calendar = Calendar.current
        let uniqueDays = Set(MockExpenseData.expenses.map { calendar.startOfDay(for: $0.date) })
        #expect(uniqueDays.count >= 3, "Expected expenses spread across at least 3 different days")
    }
}
