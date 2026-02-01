import Foundation

enum MockExpenseData {

    static let expenses: [Expense] = {
        let calendar = Calendar.current

        func date(year: Int, month: Int, day: Int, hour: Int = 12) -> Date {
            var components = DateComponents()
            components.year = year
            components.month = month
            components.day = day
            components.hour = hour
            return calendar.date(from: components)!
        }

        return [
            Expense(id: UUID(), amount: 12.50, category: .foodAndDining, description: "Coffee & pastry", date: date(year: 2026, month: 2, day: 1, hour: 9), currency: "CAD"),
            Expense(id: UUID(), amount: 45.00, category: .foodAndDining, description: "Dinner with friends", date: date(year: 2026, month: 2, day: 1, hour: 19), currency: "CAD"),
            Expense(id: UUID(), amount: 3.25, category: .transportation, description: "Bus fare", date: date(year: 2026, month: 2, day: 3), currency: "CAD"),
            Expense(id: UUID(), amount: 65.00, category: .shopping, description: "Winter jacket", date: date(year: 2026, month: 2, day: 5), currency: "CAD"),
            Expense(id: UUID(), amount: 18.99, category: .entertainment, description: "Movie tickets", date: date(year: 2026, month: 2, day: 7, hour: 20), currency: "CAD"),
            Expense(id: UUID(), amount: 120.00, category: .billsAndUtilities, description: "Electric bill", date: date(year: 2026, month: 2, day: 8), currency: "CAD"),
            Expense(id: UUID(), amount: 55.00, category: .health, description: "Pharmacy", date: date(year: 2026, month: 2, day: 10), currency: "CAD"),
            Expense(id: UUID(), amount: 32.00, category: .foodAndDining, description: "Grocery run", date: date(year: 2026, month: 2, day: 12, hour: 11), currency: "CAD"),
            Expense(id: UUID(), amount: 8.50, category: .transportation, description: "Subway pass", date: date(year: 2026, month: 2, day: 14), currency: "CAD"),
            Expense(id: UUID(), amount: 250.00, category: .travel, description: "Weekend hotel", date: date(year: 2026, month: 2, day: 15), currency: "CAD"),
            Expense(id: UUID(), amount: 75.00, category: .travel, description: "Train tickets", date: date(year: 2026, month: 2, day: 15, hour: 8), currency: "CAD"),
            Expense(id: UUID(), amount: 42.00, category: .shopping, description: "Books", date: date(year: 2026, month: 2, day: 18), currency: "CAD"),
            Expense(id: UUID(), amount: 15.00, category: .entertainment, description: "Streaming subscription", date: date(year: 2026, month: 2, day: 20), currency: "CAD"),
            Expense(id: UUID(), amount: 28.50, category: .foodAndDining, description: "Lunch takeout", date: date(year: 2026, month: 2, day: 22, hour: 13), currency: "CAD"),
            Expense(id: UUID(), amount: 90.00, category: .billsAndUtilities, description: "Internet bill", date: date(year: 2026, month: 2, day: 25), currency: "CAD"),
        ]
    }()
}
