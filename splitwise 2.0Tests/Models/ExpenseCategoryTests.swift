import Testing
import Foundation
import SwiftUI
@testable import splitwise_2_0

struct ExpenseCategoryTests {

    @Test func allCasesExist() {
        let allCases: [ExpenseCategory] = [
            .foodAndDining, .transportation, .shopping, .entertainment,
            .billsAndUtilities, .health, .travel, .other
        ]
        #expect(allCases.count == 8)
    }

    @Test func foodAndDiningDisplayName() {
        #expect(ExpenseCategory.foodAndDining.displayName == "Food & Dining")
    }

    @Test func transportationDisplayName() {
        #expect(ExpenseCategory.transportation.displayName == "Transportation")
    }

    @Test func shoppingDisplayName() {
        #expect(ExpenseCategory.shopping.displayName == "Shopping")
    }

    @Test func entertainmentDisplayName() {
        #expect(ExpenseCategory.entertainment.displayName == "Entertainment")
    }

    @Test func billsAndUtilitiesDisplayName() {
        #expect(ExpenseCategory.billsAndUtilities.displayName == "Bills & Utilities")
    }

    @Test func healthDisplayName() {
        #expect(ExpenseCategory.health.displayName == "Health")
    }

    @Test func travelDisplayName() {
        #expect(ExpenseCategory.travel.displayName == "Travel")
    }

    @Test func otherDisplayName() {
        #expect(ExpenseCategory.other.displayName == "Other")
    }

    @Test func foodAndDiningIconName() {
        #expect(ExpenseCategory.foodAndDining.iconName == "fork.knife")
    }

    @Test func transportationIconName() {
        #expect(ExpenseCategory.transportation.iconName == "car.fill")
    }

    @Test func shoppingIconName() {
        #expect(ExpenseCategory.shopping.iconName == "bag.fill")
    }

    @Test func entertainmentIconName() {
        #expect(ExpenseCategory.entertainment.iconName == "film.fill")
    }

    @Test func billsAndUtilitiesIconName() {
        #expect(ExpenseCategory.billsAndUtilities.iconName == "bolt.fill")
    }

    @Test func healthIconName() {
        #expect(ExpenseCategory.health.iconName == "heart.fill")
    }

    @Test func travelIconName() {
        #expect(ExpenseCategory.travel.iconName == "airplane")
    }

    @Test func otherIconName() {
        #expect(ExpenseCategory.other.iconName == "ellipsis.circle.fill")
    }

    @Test func categoryIsIdentifiable() {
        let category = ExpenseCategory.foodAndDining
        #expect(category.id == category)
    }

    @Test func categoryIsCaseIterable() {
        #expect(ExpenseCategory.allCases.count == 8)
    }

    @Test func foodAndDiningApiName() {
        #expect(ExpenseCategory.foodAndDining.apiName == "Food & Dining")
    }

    @Test func transportationApiName() {
        #expect(ExpenseCategory.transportation.apiName == "Transportation")
    }

    @Test func shoppingApiName() {
        #expect(ExpenseCategory.shopping.apiName == "Shopping")
    }

    @Test func entertainmentApiName() {
        #expect(ExpenseCategory.entertainment.apiName == "Entertainment")
    }

    @Test func billsAndUtilitiesApiName() {
        #expect(ExpenseCategory.billsAndUtilities.apiName == "Bills & Utilities")
    }

    @Test func healthApiName() {
        #expect(ExpenseCategory.health.apiName == "Health")
    }

    @Test func travelApiName() {
        #expect(ExpenseCategory.travel.apiName == "Travel")
    }

    @Test func otherApiName() {
        #expect(ExpenseCategory.other.apiName == "Other")
    }
}
