import SwiftUI

extension ExpenseListView {

    var calendarView: some View {
        ScrollView {
            VStack(spacing: SpacingTokens.lg) {
                calendarGrid
                if let selectedDate = viewModel.selectedCalendarDate {
                    selectedDateExpenses(for: selectedDate)
                }
            }
            .padding(.horizontal, SpacingTokens.xl)
            .padding(.vertical, SpacingTokens.md)
        }
        .accessibilityIdentifier("expenses_calendar_view")
    }

    private var calendarGrid: some View {
        VStack(spacing: SpacingTokens.sm) {
            weekdayHeaders
            let columns = Array(repeating: GridItem(.flexible(), spacing: SpacingTokens.xs), count: 7)
            LazyVGrid(columns: columns, spacing: SpacingTokens.xs) {
                ForEach(0..<viewModel.weekdayOffsetForFirstDay, id: \.self) { _ in
                    Color.clear
                        .frame(height: 44)
                }
                ForEach(viewModel.calendarDays) { day in
                    calendarDayCell(day)
                }
            }
        }
        .padding(SpacingTokens.md)
        .background(ColorTokens.backgroundSecondary)
        .cornerRadius(BorderRadiusTokens.md)
    }

    private var weekdayHeaders: some View {
        let columns = Array(repeating: GridItem(.flexible(), spacing: SpacingTokens.xs), count: 7)
        return LazyVGrid(columns: columns, spacing: SpacingTokens.xs) {
            ForEach(["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"], id: \.self) { day in
                Text(day)
                    .bmTypography(TypographyTokens.labelSmall)
                    .foregroundColor(ColorTokens.textSecondary)
                    .frame(maxWidth: .infinity)
            }
        }
    }

    private func calendarDayCell(_ day: CalendarDay) -> some View {
        let isSelected = viewModel.selectedCalendarDate.map {
            Calendar.current.isDate($0, inSameDayAs: day.date)
        } ?? false

        return Button {
            viewModel.selectedCalendarDate = day.date
        } label: {
            VStack(spacing: SpacingTokens.xxs) {
                Text("\(Calendar.current.component(.day, from: day.date))")
                    .bmTypography(TypographyTokens.bodyMedium)
                    .foregroundColor(isSelected ? ColorTokens.primaryContrast : ColorTokens.textPrimary)

                Circle()
                    .fill(day.hasExpenses ? ColorTokens.expense : Color.clear)
                    .frame(width: 6, height: 6)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 44)
            .background(isSelected ? ColorTokens.primaryMain : Color.clear)
            .cornerRadius(BorderRadiusTokens.sm)
        }
    }

    private func selectedDateExpenses(for date: Date) -> some View {
        let expenses = viewModel.expensesForDate(date)
        return VStack(spacing: SpacingTokens.sm) {
            HStack {
                Text(selectedDateHeader(date))
                    .bmTypography(TypographyTokens.headlineSmall)
                    .foregroundColor(ColorTokens.textPrimary)
                Spacer()
            }

            if expenses.isEmpty {
                Text("No expenses")
                    .bmTypography(TypographyTokens.bodyMedium)
                    .foregroundColor(ColorTokens.textSecondary)
                    .padding(.vertical, SpacingTokens.xl)
            } else {
                ForEach(expenses) { expense in
                    Button { viewModel.expenseToEdit = expense } label: {
                        expenseRow(expense)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private func selectedDateHeader(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE, MMM d"
        return formatter.string(from: date)
    }
}
