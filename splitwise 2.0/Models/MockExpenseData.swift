import Foundation

enum MockExpenseData {

    static let categoryFood = Category(
        id: UUID(uuidString: "10000000-0000-0000-0000-000000000001")!,
        displayName: "Food & Dining",
        iconName: "fork.knife",
        colorHex: "FF6B6B",
        sortOrder: 0,
        isDefault: true
    )

    static let categoryTransportation = Category(
        id: UUID(uuidString: "10000000-0000-0000-0000-000000000002")!,
        displayName: "Transportation",
        iconName: "car.fill",
        colorHex: "4ECDC4",
        sortOrder: 1,
        isDefault: true
    )

    static let categoryShopping = Category(
        id: UUID(uuidString: "10000000-0000-0000-0000-000000000003")!,
        displayName: "Shopping",
        iconName: "bag.fill",
        colorHex: "45B7D1",
        sortOrder: 2,
        isDefault: true
    )

    static let categoryEntertainment = Category(
        id: UUID(uuidString: "10000000-0000-0000-0000-000000000004")!,
        displayName: "Entertainment",
        iconName: "film.fill",
        colorHex: "96CEB4",
        sortOrder: 3,
        isDefault: true
    )

    static let categoryBillsAndUtilities = Category(
        id: UUID(uuidString: "10000000-0000-0000-0000-000000000005")!,
        displayName: "Bills & Utilities",
        iconName: "bolt.fill",
        colorHex: "DDA0DD",
        sortOrder: 4,
        isDefault: true
    )

    static let categoryHealth = Category(
        id: UUID(uuidString: "10000000-0000-0000-0000-000000000006")!,
        displayName: "Health",
        iconName: "heart.fill",
        colorHex: "F7DC6F",
        sortOrder: 5,
        isDefault: true
    )

    static let categoryTravel = Category(
        id: UUID(uuidString: "10000000-0000-0000-0000-000000000007")!,
        displayName: "Travel",
        iconName: "airplane",
        colorHex: "BB8FCE",
        sortOrder: 6,
        isDefault: true
    )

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
            Expense(id: UUID(), amount: 12.50, category: categoryFood, description: "Coffee & pastry", date: date(year: 2026, month: 2, day: 1, hour: 9), currency: "CAD"),
            Expense(id: UUID(), amount: 45.00, category: categoryFood, description: "Dinner with friends", date: date(year: 2026, month: 2, day: 1, hour: 19), currency: "CAD"),
            Expense(id: UUID(), amount: 3.25, category: categoryTransportation, description: "Bus fare", date: date(year: 2026, month: 2, day: 3), currency: "CAD"),
            Expense(id: UUID(), amount: 65.00, category: categoryShopping, description: "Winter jacket", date: date(year: 2026, month: 2, day: 5), currency: "CAD"),
            Expense(id: UUID(), amount: 18.99, category: categoryEntertainment, description: "Movie tickets", date: date(year: 2026, month: 2, day: 7, hour: 20), currency: "CAD"),
            Expense(id: UUID(), amount: 120.00, category: categoryBillsAndUtilities, description: "Electric bill", date: date(year: 2026, month: 2, day: 8), currency: "CAD"),
            Expense(id: UUID(), amount: 55.00, category: categoryHealth, description: "Pharmacy", date: date(year: 2026, month: 2, day: 10), currency: "CAD"),
            Expense(id: UUID(), amount: 32.00, category: categoryFood, description: "Grocery run", date: date(year: 2026, month: 2, day: 12, hour: 11), currency: "CAD"),
            Expense(id: UUID(), amount: 8.50, category: categoryTransportation, description: "Subway pass", date: date(year: 2026, month: 2, day: 14), currency: "CAD"),
            Expense(id: UUID(), amount: 250.00, category: categoryTravel, description: "Weekend hotel", date: date(year: 2026, month: 2, day: 15), currency: "CAD"),
            Expense(id: UUID(), amount: 75.00, category: categoryTravel, description: "Train tickets", date: date(year: 2026, month: 2, day: 15, hour: 8), currency: "CAD"),
            Expense(id: UUID(), amount: 42.00, category: categoryShopping, description: "Books", date: date(year: 2026, month: 2, day: 18), currency: "CAD"),
            Expense(id: UUID(), amount: 15.00, category: categoryEntertainment, description: "Streaming subscription", date: date(year: 2026, month: 2, day: 20), currency: "CAD"),
            Expense(id: UUID(), amount: 28.50, category: categoryFood, description: "Lunch takeout", date: date(year: 2026, month: 2, day: 22, hour: 13), currency: "CAD"),
            Expense(id: UUID(), amount: 90.00, category: categoryBillsAndUtilities, description: "Internet bill", date: date(year: 2026, month: 2, day: 25), currency: "CAD"),
        ]
    }()
}
