import SwiftUI

extension ExpenseListView {

    var dailyView: some View {
        ScrollView {
            LazyVStack(spacing: SpacingTokens.lg) {
                ForEach(viewModel.dailyGroupedExpenses, id: \.date) { group in
                    daySection(date: group.date, expenses: group.expenses)
                }
            }
            .padding(.horizontal, SpacingTokens.xl)
            .padding(.vertical, SpacingTokens.md)
        }
        .accessibilityIdentifier("expenses_daily_view")
    }

    private func daySection(date: Date, expenses: [Expense]) -> some View {
        VStack(spacing: SpacingTokens.sm) {
            dayHeader(date: date, expenses: expenses)
            ForEach(expenses) { expense in
                Button { viewModel.expenseToEdit = expense } label: {
                    expenseRow(expense)
                }
                .buttonStyle(.plain)
            }
        }
    }

    private func dayHeader(date: Date, expenses: [Expense]) -> some View {
        HStack(spacing: SpacingTokens.sm) {
            Text(dayNumber(from: date))
                .bmTypography(TypographyTokens.displaySmall)
                .foregroundColor(ColorTokens.textPrimary)

            Text(dayOfWeek(from: date))
                .bmTypography(TypographyTokens.labelSmall)
                .foregroundColor(ColorTokens.primaryContrast)
                .padding(.horizontal, SpacingTokens.sm)
                .padding(.vertical, SpacingTokens.xs)
                .background(ColorTokens.primaryMain)
                .cornerRadius(BorderRadiusTokens.xs)

            Spacer()

            let total = expenses.reduce(0) { $0 + $1.amount }
            Text(formattedAmount(total))
                .bmTypography(TypographyTokens.headlineSmall)
                .foregroundColor(ColorTokens.textPrimary)
        }
    }

    func expenseRow(_ expense: Expense) -> some View {
        HStack(spacing: SpacingTokens.md) {
            Image(systemName: expense.category?.iconName ?? "ellipsis.circle.fill")
                .foregroundColor(expense.category?.color ?? ColorTokens.categoryOther)
                .frame(width: 24, height: 24)

            VStack(alignment: .leading, spacing: SpacingTokens.xxs) {
                Text(expense.category?.displayName ?? "Uncategorized")
                    .bmTypography(TypographyTokens.labelMedium)
                    .foregroundColor(ColorTokens.textPrimary)
                Text(expense.description)
                    .bmTypography(TypographyTokens.bodySmall)
                    .foregroundColor(ColorTokens.textSecondary)
            }

            Spacer()

            Text(formattedAmount(expense.amount))
                .bmTypography(TypographyTokens.labelMedium)
                .foregroundColor(ColorTokens.textPrimary)
        }
        .padding(SpacingTokens.md)
        .background(ColorTokens.backgroundSecondary)
        .cornerRadius(BorderRadiusTokens.md)
    }

    private func dayNumber(from date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "d"
        return formatter.string(from: date)
    }

    private func dayOfWeek(from date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEE"
        return formatter.string(from: date)
    }
}
