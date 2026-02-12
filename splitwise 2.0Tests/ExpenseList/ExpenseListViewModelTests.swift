import Testing
import Foundation
@testable import splitwise_2_0

@MainActor
struct ExpenseListViewModelTests {

    private static let testCurrentUserId = "test-user-id-123"
    private static let feb1 = makeDate(year: 2026, month: 2, day: 1)
    private static let feb5 = makeDate(year: 2026, month: 2, day: 5)
    private static let feb10 = makeDate(year: 2026, month: 2, day: 10)
    private static let feb15 = makeDate(year: 2026, month: 2, day: 15)
    private static let jan20 = makeDate(year: 2026, month: 1, day: 20)
    private static let mar5 = makeDate(year: 2026, month: 3, day: 5)

    private static func makeDate(year: Int, month: Int, day: Int) -> Date {
        var components = DateComponents()
        components.year = year
        components.month = month
        components.day = day
        components.hour = 12
        return Calendar.current.date(from: components)!
    }

    private static func makeCategory(_ name: String) -> splitwise_2_0.Category {
        splitwise_2_0.Category(id: UUID(), displayName: name, iconName: "circle", colorHex: "000000", sortOrder: 0, isDefault: false)
    }

    private static var testExpenses: [Expense] {
        [
            Expense(id: UUID(), amount: 25.00, category: makeCategory("Food & Dining"), description: "Lunch", date: feb15, currency: "CAD"),
            Expense(id: UUID(), amount: 15.00, category: makeCategory("Transportation"), description: "Bus", date: feb15, currency: "CAD"),
            Expense(id: UUID(), amount: 50.00, category: makeCategory("Shopping"), description: "Groceries", date: feb10, currency: "CAD"),
            Expense(id: UUID(), amount: 30.00, category: makeCategory("Entertainment"), description: "Movie", date: feb5, currency: "CAD"),
            Expense(id: UUID(), amount: 100.00, category: makeCategory("Bills & Utilities"), description: "Electric", date: feb1, currency: "CAD"),
            Expense(id: UUID(), amount: 45.00, category: makeCategory("Health"), description: "Pharmacy", date: jan20, currency: "CAD"),
            Expense(id: UUID(), amount: 200.00, category: makeCategory("Travel"), description: "Flight", date: mar5, currency: "CAD"),
        ]
    }

    private func makeViewModel(
        currentUserId: String = testCurrentUserId,
        expenseService: ExpenseServiceProtocol = MockExpenseService(),
        expenses: [Expense]? = nil
    ) -> ExpenseListViewModel {
        let vm = ExpenseListViewModel(
            currentUserId: currentUserId,
            expenseService: expenseService,
            expenses: expenses ?? Self.testExpenses
        )
        return vm
    }

    // MARK: - Default State

    @Test func defaultTabIsDaily() {
        let vm = makeViewModel()
        #expect(vm.selectedTab == .daily)
    }

    @Test func defaultCurrentMonthIsCurrentMonth() {
        let vm = makeViewModel()
        let calendar = Calendar.current
        let now = Date()
        #expect(calendar.component(.month, from: vm.currentMonth) == calendar.component(.month, from: now))
        #expect(calendar.component(.year, from: vm.currentMonth) == calendar.component(.year, from: now))
    }

    @Test func expensesAreStored() {
        let vm = makeViewModel()
        #expect(vm.expenses.count == 7)
    }

    // MARK: - Tab Selection

    @Test func canChangeToCalendarTab() {
        let vm = makeViewModel()
        vm.selectedTab = .calendar
        #expect(vm.selectedTab == .calendar)
    }

    @Test func canChangeToMonthlyTab() {
        let vm = makeViewModel()
        vm.selectedTab = .monthly
        #expect(vm.selectedTab == .monthly)
    }

    // MARK: - Month Display String

    @Test func monthDisplayStringFormatsCorrectly() {
        let vm = makeViewModel()
        vm.currentMonth = Self.feb1
        #expect(vm.monthDisplayString == "Feb 2026")
    }

    @Test func monthDisplayStringForJanuary() {
        let vm = makeViewModel()
        vm.currentMonth = Self.jan20
        #expect(vm.monthDisplayString == "Jan 2026")
    }

    @Test func monthDisplayStringForMarch() {
        let vm = makeViewModel()
        vm.currentMonth = Self.mar5
        #expect(vm.monthDisplayString == "Mar 2026")
    }

    // MARK: - Month Navigation

    @Test func goToPreviousMonthDecrements() {
        let vm = makeViewModel()
        vm.currentMonth = Self.feb1
        vm.goToPreviousMonth()
        let calendar = Calendar.current
        #expect(calendar.component(.month, from: vm.currentMonth) == 1)
        #expect(calendar.component(.year, from: vm.currentMonth) == 2026)
    }

    @Test func goToNextMonthIncrements() {
        let vm = makeViewModel()
        vm.currentMonth = Self.feb1
        vm.goToNextMonth()
        let calendar = Calendar.current
        #expect(calendar.component(.month, from: vm.currentMonth) == 3)
        #expect(calendar.component(.year, from: vm.currentMonth) == 2026)
    }

    @Test func goToPreviousMonthFromJanuaryGoesToDecember() {
        let vm = makeViewModel()
        vm.currentMonth = Self.makeDate(year: 2026, month: 1, day: 1)
        vm.goToPreviousMonth()
        let calendar = Calendar.current
        #expect(calendar.component(.month, from: vm.currentMonth) == 12)
        #expect(calendar.component(.year, from: vm.currentMonth) == 2025)
    }

    @Test func goToNextMonthFromDecemberGoesToJanuary() {
        let vm = makeViewModel()
        vm.currentMonth = Self.makeDate(year: 2025, month: 12, day: 1)
        vm.goToNextMonth()
        let calendar = Calendar.current
        #expect(calendar.component(.month, from: vm.currentMonth) == 1)
        #expect(calendar.component(.year, from: vm.currentMonth) == 2026)
    }

    // MARK: - Daily Grouped Expenses

    @Test func dailyGroupedExpensesGroupsByDate() {
        let vm = makeViewModel()
        vm.currentMonth = Self.feb1
        let groups = vm.dailyGroupedExpenses
        // Feb has 4 different days: feb1, feb5, feb10, feb15
        #expect(groups.count == 4)
    }

    @Test func dailyGroupedExpensesSortedDescending() {
        let vm = makeViewModel()
        vm.currentMonth = Self.feb1
        let groups = vm.dailyGroupedExpenses
        // First group should be the most recent date (feb15)
        #expect(groups.first!.expenses.count == 2) // feb15 has 2 expenses
    }

    @Test func dailyGroupedExpensesOnlyIncludesCurrentMonth() {
        let vm = makeViewModel()
        vm.currentMonth = Self.feb1
        let groups = vm.dailyGroupedExpenses
        let totalExpenses = groups.reduce(0) { $0 + $1.expenses.count }
        // Only feb expenses: feb1, feb5, feb10, feb15(x2) = 5
        #expect(totalExpenses == 5)
    }

    @Test func dailyGroupedExpensesForJanuary() {
        let vm = makeViewModel()
        vm.currentMonth = Self.jan20
        let groups = vm.dailyGroupedExpenses
        #expect(groups.count == 1)
        #expect(groups.first!.expenses.count == 1)
    }

    // MARK: - Total Expenses

    @Test func totalExpensesSumsCurrentMonth() {
        let vm = makeViewModel()
        vm.currentMonth = Self.feb1
        // feb: 25 + 15 + 50 + 30 + 100 = 220
        #expect(vm.totalExpenses == 220.00)
    }

    @Test func totalExpensesForJanuary() {
        let vm = makeViewModel()
        vm.currentMonth = Self.jan20
        #expect(vm.totalExpenses == 45.00)
    }

    @Test func totalExpensesForEmptyMonth() {
        let vm = makeViewModel()
        vm.currentMonth = Self.makeDate(year: 2025, month: 6, day: 1)
        #expect(vm.totalExpenses == 0.00)
    }

    // MARK: - Monthly Grouped Expenses

    @Test func monthlyGroupedExpensesGroupsByMonth() {
        let vm = makeViewModel()
        let groups = vm.monthlyGroupedExpenses
        // 3 months: jan, feb, mar
        #expect(groups.count == 3)
    }

    @Test func monthlyGroupedExpensesSortedDescending() {
        let vm = makeViewModel()
        let groups = vm.monthlyGroupedExpenses
        // First group should be most recent month (March)
        #expect(groups.first!.total == 200.00)
    }

    @Test func monthlyGroupedExpensesHasCorrectTotals() {
        let vm = makeViewModel()
        let groups = vm.monthlyGroupedExpenses
        let febGroup = groups.first(where: {
            Calendar.current.component(.month, from: $0.month) == 2
        })
        #expect(febGroup != nil)
        #expect(febGroup!.total == 220.00)
    }

    // MARK: - Calendar Days

    @Test func calendarDaysReturnsCorrectCountForFebruary2026() {
        let vm = makeViewModel()
        vm.currentMonth = Self.feb1
        let days = vm.calendarDays
        // Feb 2026 has 28 days
        #expect(days.count == 28)
    }

    @Test func calendarDaysHaveExpenseTotals() {
        let vm = makeViewModel()
        vm.currentMonth = Self.feb1
        let days = vm.calendarDays
        let day15 = days.first(where: { Calendar.current.component(.day, from: $0.date) == 15 })
        #expect(day15 != nil)
        #expect(day15!.total == 40.00) // 25 + 15
    }

    @Test func calendarDaysWithNoExpensesHaveZeroTotal() {
        let vm = makeViewModel()
        vm.currentMonth = Self.feb1
        let days = vm.calendarDays
        let day2 = days.first(where: { Calendar.current.component(.day, from: $0.date) == 2 })
        #expect(day2 != nil)
        #expect(day2!.total == 0.00)
    }

    @Test func calendarDaysHasExpensesFlag() {
        let vm = makeViewModel()
        vm.currentMonth = Self.feb1
        let days = vm.calendarDays
        let day15 = days.first(where: { Calendar.current.component(.day, from: $0.date) == 15 })
        let day2 = days.first(where: { Calendar.current.component(.day, from: $0.date) == 2 })
        #expect(day15!.hasExpenses == true)
        #expect(day2!.hasExpenses == false)
    }

    // MARK: - Expenses For Date

    @Test func expensesForDateReturnsMatchingExpenses() {
        let vm = makeViewModel()
        vm.currentMonth = Self.feb1
        let expenses = vm.expensesForDate(Self.feb15)
        #expect(expenses.count == 2)
    }

    @Test func expensesForDateReturnsEmptyForNoExpenses() {
        let vm = makeViewModel()
        vm.currentMonth = Self.feb1
        let day2 = Self.makeDate(year: 2026, month: 2, day: 2)
        let expenses = vm.expensesForDate(day2)
        #expect(expenses.isEmpty)
    }

    @Test func currentUserIdIsInjected() {
        let customUserId = "custom-user-456"
        let vm = makeViewModel(currentUserId: customUserId)
        #expect(vm.currentUserId == customUserId)
    }

    @Test func defaultIsLoadingIsFalse() {
        let vm = makeViewModel()
        #expect(vm.isLoading == false)
    }

    @Test func defaultErrorMessageIsNil() {
        let vm = makeViewModel()
        #expect(vm.errorMessage == nil)
    }

    @Test func defaultShowErrorIsFalse() {
        let vm = makeViewModel()
        #expect(vm.showError == false)
    }

    @Test func fetchExpensesCallsServiceWithUserId() async {
        let mock = MockExpenseService()
        let vm = makeViewModel(currentUserId: "user-789", expenseService: mock, expenses: [])

        await vm.fetchExpenses()

        #expect(mock.lastFetchExpensesUserId == "user-789")
        #expect(mock.fetchExpensesCallCount == 1)
    }

    @Test func fetchExpensesUpdatesExpensesOnSuccess() async {
        let mock = MockExpenseService()
        mock.expensesToReturn = Self.testExpenses
        let vm = makeViewModel(expenseService: mock, expenses: [])

        await vm.fetchExpenses()

        #expect(vm.expenses.count == 7)
    }

    @Test func fetchExpensesSetsIsLoadingToFalseAfterSuccess() async {
        let mock = MockExpenseService()
        let vm = makeViewModel(expenseService: mock, expenses: [])

        await vm.fetchExpenses()

        #expect(vm.isLoading == false)
    }

    @Test func fetchExpensesSetsErrorOnFailure() async {
        let mock = MockExpenseService()
        mock.shouldThrow = true
        let vm = makeViewModel(expenseService: mock, expenses: [])

        await vm.fetchExpenses()

        #expect(vm.showError == true)
        #expect(vm.errorMessage != nil)
    }

    @Test func fetchExpensesSetsIsLoadingToFalseAfterFailure() async {
        let mock = MockExpenseService()
        mock.shouldThrow = true
        let vm = makeViewModel(expenseService: mock, expenses: [])

        await vm.fetchExpenses()

        #expect(vm.isLoading == false)
    }

    @Test func fetchExpensesDoesNotUpdateExpensesOnFailure() async {
        let mock = MockExpenseService()
        mock.shouldThrow = true
        let initialExpenses = [
            Expense(id: UUID(), amount: 10.0, category: nil, description: "Initial", date: Date(), currency: "USD")
        ]
        let vm = makeViewModel(expenseService: mock, expenses: initialExpenses)

        await vm.fetchExpenses()

        #expect(vm.expenses.count == 1)
        #expect(vm.expenses[0].description == "Initial")
    }

    @Test func fetchExpensesCanBeCalledMultipleTimes() async {
        let mock = MockExpenseService()
        mock.expensesToReturn = Self.testExpenses
        let vm = makeViewModel(expenseService: mock, expenses: [])

        await vm.fetchExpenses()
        #expect(mock.fetchExpensesCallCount == 1)
        #expect(vm.expenses.count == 7)

        await vm.fetchExpenses()
        #expect(mock.fetchExpensesCallCount == 2)
    }

    @Test func defaultExpenseToEditIsNil() {
        let vm = makeViewModel()
        #expect(vm.expenseToEdit == nil)
    }

    @Test func settingExpenseToEditStoresExpense() {
        let vm = makeViewModel()
        let expense = Self.testExpenses[0]
        vm.expenseToEdit = expense
        #expect(vm.expenseToEdit?.id == expense.id)
    }

    @Test func clearingExpenseToEditSetsNil() {
        let vm = makeViewModel()
        vm.expenseToEdit = Self.testExpenses[0]
        vm.expenseToEdit = nil
        #expect(vm.expenseToEdit == nil)
    }
}
