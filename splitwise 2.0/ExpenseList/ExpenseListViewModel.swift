import SwiftUI
import Combine

enum ExpenseTab: String, CaseIterable {
    case daily = "Daily"
    case calendar = "Calendar"
    case monthly = "Monthly"
}

struct CalendarDay: Identifiable {
    let date: Date
    let total: Double
    let hasExpenses: Bool

    var id: Date { date }
}

@MainActor
class ExpenseListViewModel: ObservableObject {
    let currentUserId: String

    @Published var selectedTab: ExpenseTab = .daily
    @Published var currentMonth: Date = Date()
    @Published var expenses: [Expense]
    @Published var selectedCalendarDate: Date?
    @Published var isLoading: Bool = false
    @Published var errorMessage: String? = nil
    @Published var showError: Bool = false
    @Published var expenseToEdit: Expense? = nil

    private let calendar = Calendar.current
    private let expenseService: ExpenseServiceProtocol

    init(
        currentUserId: String,
        expenseService: ExpenseServiceProtocol = SupabaseExpenseService(),
        expenses: [Expense] = []
    ) {
        self.currentUserId = currentUserId
        self.expenseService = expenseService
        self.expenses = expenses
    }

    func fetchExpenses() async {
        guard !currentUserId.isEmpty else {
            print("⚠️ fetchExpenses: No user ID available")
            return
        }

        print("📡 fetchExpenses: Fetching for user ID: \(currentUserId)")
        isLoading = true
        defer { isLoading = false }

        do {
            expenses = try await expenseService.fetchExpenses(for: currentUserId)
            print("✅ fetchExpenses: Loaded \(expenses.count) expenses")
        } catch {
            print("❌ fetchExpenses error: \(error)")
            errorMessage = error.localizedDescription
            showError = true
        }
    }

    var monthDisplayString: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM yyyy"
        return formatter.string(from: currentMonth)
    }

    func goToPreviousMonth() {
        if let newMonth = calendar.date(byAdding: .month, value: -1, to: currentMonth) {
            currentMonth = newMonth
        }
    }

    func goToNextMonth() {
        if let newMonth = calendar.date(byAdding: .month, value: 1, to: currentMonth) {
            currentMonth = newMonth
        }
    }

    private var currentMonthExpenses: [Expense] {
        expenses.filter { expense in
            calendar.isDate(expense.date, equalTo: currentMonth, toGranularity: .month)
        }
    }

    var dailyGroupedExpenses: [(date: Date, expenses: [Expense])] {
        let filtered = currentMonthExpenses
        let grouped = Dictionary(grouping: filtered) { expense in
            calendar.startOfDay(for: expense.date)
        }
        return grouped
            .map { (date: $0.key, expenses: $0.value) }
            .sorted { $0.date > $1.date }
    }

    var totalExpenses: Double {
        currentMonthExpenses.reduce(0) { $0 + $1.amount }
    }

    var monthlyGroupedExpenses: [(month: Date, expenses: [Expense], total: Double)] {
        let grouped = Dictionary(grouping: expenses) { expense in
            let components = calendar.dateComponents([.year, .month], from: expense.date)
            return calendar.date(from: components)!
        }
        return grouped
            .map { (month: $0.key, expenses: $0.value, total: $0.value.reduce(0) { $0 + $1.amount }) }
            .sorted { $0.month > $1.month }
    }

    var calendarDays: [CalendarDay] {
        let range = calendar.range(of: .day, in: .month, for: currentMonth)!
        let components = calendar.dateComponents([.year, .month], from: currentMonth)

        return range.map { day in
            var dayComponents = components
            dayComponents.day = day
            let date = calendar.date(from: dayComponents)!
            let dayExpenses = currentMonthExpenses.filter { calendar.isDate($0.date, inSameDayAs: date) }
            let total = dayExpenses.reduce(0) { $0 + $1.amount }
            return CalendarDay(date: date, total: total, hasExpenses: !dayExpenses.isEmpty)
        }
    }

    func expensesForDate(_ date: Date) -> [Expense] {
        currentMonthExpenses.filter { calendar.isDate($0.date, inSameDayAs: date) }
    }

    var weekdayOffsetForFirstDay: Int {
        let components = calendar.dateComponents([.year, .month], from: currentMonth)
        let firstDay = calendar.date(from: components)!
        return (calendar.component(.weekday, from: firstDay) - calendar.firstWeekday + 7) % 7
    }
}
