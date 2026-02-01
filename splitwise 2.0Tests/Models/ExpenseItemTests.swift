import Testing
import Foundation
@testable import splitwise_2_0

struct ExpenseItemTests {

    @Test func defaultIdIsUnique() {
        let item1 = ExpenseItem()
        let item2 = ExpenseItem()
        #expect(item1.id != item2.id)
    }

    @Test func defaultAmountIsEmpty() {
        let item = ExpenseItem()
        #expect(item.amount == "")
    }

    @Test func defaultCategoryIsOther() {
        let item = ExpenseItem()
        #expect(item.selectedCategory == .other)
    }

    @Test func defaultNoteIsEmpty() {
        let item = ExpenseItem()
        #expect(item.note == "")
    }

    @Test func defaultSplitMethodIsEqual() {
        let item = ExpenseItem()
        #expect(item.splitMethod == .equal)
    }

    @Test func defaultPercentageSplitsIsEmpty() {
        let item = ExpenseItem()
        #expect(item.percentageSplits.isEmpty)
    }

    @Test func defaultExactSplitsIsEmpty() {
        let item = ExpenseItem()
        #expect(item.exactSplits.isEmpty)
    }

    @Test func defaultShowSplitDetailsIsFalse() {
        let item = ExpenseItem()
        #expect(item.showSplitDetails == false)
    }

    @Test func customValuesArePreserved() {
        let id = UUID()
        let item = ExpenseItem(
            id: id,
            amount: "42.50",
            selectedCategory: .foodAndDining,
            note: "Lunch",
            splitMethod: .percentage,
            percentageSplits: ["user-1": "50"],
            exactSplits: ["user-1": "25"],
            showSplitDetails: true
        )
        #expect(item.id == id)
        #expect(item.amount == "42.50")
        #expect(item.selectedCategory == .foodAndDining)
        #expect(item.note == "Lunch")
        #expect(item.splitMethod == .percentage)
        #expect(item.percentageSplits["user-1"] == "50")
        #expect(item.exactSplits["user-1"] == "25")
        #expect(item.showSplitDetails == true)
    }

    @Test func identifiableConformance() {
        let item = ExpenseItem()
        #expect(item.id == item.id)
    }
}
