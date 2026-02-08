import Testing
import Foundation
@testable import splitwise_2_0

struct ExpenseTests {

    private static let testId = UUID(uuidString: "a1b2c3d4-e5f6-7890-abcd-ef1234567890")!
    private static let testDate = Date(timeIntervalSince1970: 1738368000) // Feb 1, 2026

    private static let testCategory = Category(
        id: UUID(uuidString: "c1c2c3c4-d5d6-7890-abcd-ef1234567890")!,
        displayName: "Food & Dining",
        iconName: "fork.knife",
        colorHex: "FF6B6B",
        sortOrder: 0,
        isDefault: true
    )

    private static var sampleExpense: Expense {
        Expense(
            id: testId,
            amount: 42.50,
            category: testCategory,
            description: "Lunch at cafe",
            date: testDate,
            currency: "CAD"
        )
    }

    @Test func storesId() {
        let expense = Self.sampleExpense
        #expect(expense.id == Self.testId)
    }

    @Test func storesAmount() {
        let expense = Self.sampleExpense
        #expect(expense.amount == 42.50)
    }

    @Test func storesCategory() {
        let expense = Self.sampleExpense
        #expect(expense.category?.displayName == "Food & Dining")
    }

    @Test func storesDescription() {
        let expense = Self.sampleExpense
        #expect(expense.description == "Lunch at cafe")
    }

    @Test func storesDate() {
        let expense = Self.sampleExpense
        #expect(expense.date == Self.testDate)
    }

    @Test func storesCurrency() {
        let expense = Self.sampleExpense
        #expect(expense.currency == "CAD")
    }

    @Test func conformsToIdentifiable() {
        let expense = Self.sampleExpense
        let id: UUID = expense.id
        #expect(id == Self.testId)
    }

    @Test func conformsToEquatable() {
        let expense1 = Self.sampleExpense
        let expense2 = Expense(
            id: Self.testId,
            amount: 42.50,
            category: Self.testCategory,
            description: "Lunch at cafe",
            date: Self.testDate,
            currency: "CAD"
        )
        #expect(expense1 == expense2)
    }

    @Test func notEqualWithDifferentId() {
        let expense1 = Self.sampleExpense
        let expense2 = Expense(
            id: UUID(),
            amount: 42.50,
            category: Self.testCategory,
            description: "Lunch at cafe",
            date: Self.testDate,
            currency: "CAD"
        )
        #expect(expense1 != expense2)
    }

    @Test func notEqualWithDifferentAmount() {
        let expense1 = Self.sampleExpense
        let expense2 = Expense(
            id: Self.testId,
            amount: 99.99,
            category: Self.testCategory,
            description: "Lunch at cafe",
            date: Self.testDate,
            currency: "CAD"
        )
        #expect(expense1 != expense2)
    }
}
