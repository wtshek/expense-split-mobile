import SwiftUI

struct ExpenseListView: View {
    @ObservedObject var authViewModel: AuthViewModel
    @StateObject var viewModel: ExpenseListViewModel
    var refreshTrigger: UUID

    init(authViewModel: AuthViewModel, refreshTrigger: UUID = UUID()) {
        self.authViewModel = authViewModel
        self.refreshTrigger = refreshTrigger
        let userId = authViewModel.currentUser?.idString ?? ""
        _viewModel = StateObject(wrappedValue: ExpenseListViewModel(currentUserId: userId))
    }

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
            .task {
                await viewModel.fetchExpenses()
            }
            .onChange(of: refreshTrigger) { _, _ in
                Task {
                    await viewModel.fetchExpenses()
                }
            }
            .alert("Error", isPresented: $viewModel.showError) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(viewModel.errorMessage ?? "An unexpected error occurred.")
            }
            .sheet(item: $viewModel.expenseToEdit, onDismiss: {
                Task { await viewModel.fetchExpenses() }
            }) { expense in
                AddExpenseView(authViewModel: authViewModel, editingExpense: expense)
            }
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
            .accessibilityIdentifier("expenses_prev_month_button")

            Spacer()

            Text(viewModel.monthDisplayString)
                .bmTypography(TypographyTokens.headlineLarge)
                .foregroundColor(ColorTokens.textPrimary)
                .accessibilityIdentifier("expenses_month_label")

            Spacer()

            Button {
                viewModel.goToNextMonth()
            } label: {
                Image(systemName: "chevron.right")
                    .foregroundColor(ColorTokens.textPrimary)
                    .bmTypography(TypographyTokens.headlineMedium)
            }
            .accessibilityIdentifier("expenses_next_month_button")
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
                .accessibilityIdentifier("expenses_\(tab.rawValue.lowercased())_tab")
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
            Spacer()

            HStack{
                Text("Total")
                    .bmTypography(TypographyTokens.labelSmall)
                    .foregroundColor(ColorTokens.textSecondary)
                Text(formattedAmount(viewModel.totalExpenses))
                    .bmTypography(TypographyTokens.headlineMedium)
                    .foregroundColor(ColorTokens.textPrimary)
            }
            .accessibilityIdentifier("expenses_total_label")
        }
        .padding(.horizontal, SpacingTokens.xl)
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
    ExpenseListView(authViewModel: AuthViewModel())
}
