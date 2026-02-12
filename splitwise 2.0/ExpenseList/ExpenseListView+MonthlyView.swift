import SwiftUI

extension ExpenseListView {

    var monthlyView: some View {
        ScrollView {
            LazyVStack(spacing: SpacingTokens.sm) {
                ForEach(viewModel.monthlyGroupedExpenses, id: \.month) { group in
                    monthRow(month: group.month, total: group.total, count: group.expenses.count)
                }
            }
            .padding(.horizontal, SpacingTokens.xl)
            .padding(.vertical, SpacingTokens.md)
        }
        .accessibilityIdentifier("expenses_monthly_view")
    }

    private func monthRow(month: Date, total: Double, count: Int) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: SpacingTokens.xs) {
                Text(monthName(from: month))
                    .bmTypography(TypographyTokens.headlineSmall)
                    .foregroundColor(ColorTokens.textPrimary)
                Text("\(count) expense\(count == 1 ? "" : "s")")
                    .bmTypography(TypographyTokens.bodySmall)
                    .foregroundColor(ColorTokens.textSecondary)
            }

            Spacer()

            Text(formattedAmount(total))
                .bmTypography(TypographyTokens.headlineMedium)
                .foregroundColor(ColorTokens.textPrimary)
        }
        .padding(SpacingTokens.lg)
        .background(ColorTokens.backgroundSecondary)
        .cornerRadius(BorderRadiusTokens.md)
    }

    private func monthName(from date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM yyyy"
        return formatter.string(from: date)
    }
}
