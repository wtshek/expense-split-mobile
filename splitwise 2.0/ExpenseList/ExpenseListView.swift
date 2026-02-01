import SwiftUI

struct ExpenseListView: View {
    @StateObject var viewModel = ExpenseListViewModel()

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                monthSelector
                tabPicker
                summaryBar
                Divider()
                tabContent
            }
            .background(ColorTokens.backgroundPrimary)
            .navigationTitle("Expenses")
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    private var monthSelector: some View {
        HStack {
            Button {
                viewModel.goToPreviousMonth()
            } label: {
                Image(systemName: "chevron.left")
                    .foregroundColor(ColorTokens.textPrimary)
                    .bmTypography(TypographyTokens.headlineMedium)
            }

            Spacer()

            Text(viewModel.monthDisplayString)
                .bmTypography(TypographyTokens.headlineLarge)
                .foregroundColor(ColorTokens.textPrimary)

            Spacer()

            Button {
                viewModel.goToNextMonth()
            } label: {
                Image(systemName: "chevron.right")
                    .foregroundColor(ColorTokens.textPrimary)
                    .bmTypography(TypographyTokens.headlineMedium)
            }
        }
        .padding(.horizontal, SpacingTokens.xl)
        .padding(.vertical, SpacingTokens.md)
    }

    private var tabPicker: some View {
        HStack(spacing: 0) {
            ForEach(ExpenseTab.allCases, id: \.self) { tab in
                Button {
                    withAnimation(Animation.easeInOut(duration: 0.2)) {
                        viewModel.selectedTab = tab
                    }
                } label: {
                    Text(tab.rawValue)
                        .bmTypography(TypographyTokens.labelMedium)
                        .foregroundColor(
                            viewModel.selectedTab == tab
                                ? ColorTokens.primaryContrast
                                : ColorTokens.textSecondary
                        )
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, SpacingTokens.sm)
                        .background(
                            viewModel.selectedTab == tab
                                ? ColorTokens.primaryMain
                                : ColorTokens.backgroundSecondary
                        )
                        .cornerRadius(BorderRadiusTokens.sm)
                }
            }
        }
        .padding(SpacingTokens.xs)
        .background(ColorTokens.backgroundSecondary)
        .cornerRadius(BorderRadiusTokens.md)
        .padding(.horizontal, SpacingTokens.xl)
        .padding(.bottom, SpacingTokens.md)
    }

    private var summaryBar: some View {
        HStack {
            VStack(alignment: .leading, spacing: SpacingTokens.xs) {
                Text("Expenses")
                    .bmTypography(TypographyTokens.labelSmall)
                    .foregroundColor(ColorTokens.textSecondary)
                Text(formattedAmount(viewModel.totalExpenses))
                    .bmTypography(TypographyTokens.headlineMedium)
                    .foregroundColor(ColorTokens.textPrimary)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: SpacingTokens.xs) {
                Text("Total")
                    .bmTypography(TypographyTokens.labelSmall)
                    .foregroundColor(ColorTokens.textSecondary)
                Text(formattedAmount(viewModel.totalExpenses))
                    .bmTypography(TypographyTokens.headlineMedium)
                    .foregroundColor(ColorTokens.textPrimary)
            }
        }
        .padding(.horizontal, SpacingTokens.xl)
        .padding(.vertical, SpacingTokens.md)
    }

    @ViewBuilder
    private var tabContent: some View {
        switch viewModel.selectedTab {
        case .daily:
            dailyView
        case .calendar:
            calendarView
        case .monthly:
            monthlyView
        }
    }

    func formattedAmount(_ amount: Double) -> String {
        String(format: "$%.2f", amount)
    }
}

#Preview {
    ExpenseListView()
}
