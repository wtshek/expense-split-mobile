import SwiftUI

extension GroupTransactionsView {

    var transactionList: some View {
        ScrollView {
            LazyVStack(spacing: 0) {
                ForEach(groupedByMonth(), id: \.month) { section in
                    monthDivider(section.month)
                    ForEach(section.transactions) { transaction in
                        transactionRow(transaction)
                            .onAppear {
                                if transaction.id == viewModel.transactions.last?.id {
                                    Task { await viewModel.loadMore() }
                                }
                            }
                    }
                }

                if viewModel.isLoadingMore {
                    ProgressView()
                        .padding(SpacingTokens.lg)
                }
            }
            .padding(.horizontal, SpacingTokens.xl)
        }
    }

    private func monthDivider(_ month: String) -> some View {
        HStack {
            Text(month)
                .bmTypography(TypographyTokens.labelMedium)
                .foregroundColor(ColorTokens.textTertiary)
            Spacer()
        }
        .padding(.vertical, SpacingTokens.sm)
        .padding(.top, SpacingTokens.sm)
    }

    private func transactionRow(_ transaction: GroupTransaction) -> some View {
        HStack(spacing: SpacingTokens.md) {
            Image(systemName: "dollarsign.circle.fill")
                .font(.system(size: IconTokens.sm))
                .foregroundColor(ColorTokens.primaryMain)

            VStack(alignment: .leading, spacing: SpacingTokens.xxs) {
                Text(transaction.description)
                    .bmTypography(TypographyTokens.labelMedium)
                    .foregroundColor(ColorTokens.textPrimary)
                Text("Paid by \(transaction.paidByName)")
                    .bmTypography(TypographyTokens.bodySmall)
                    .foregroundColor(ColorTokens.textTertiary)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: SpacingTokens.xxs) {
                Text(formattedBalance(transaction.amount))
                    .bmTypography(TypographyTokens.labelMedium)
                    .foregroundColor(ColorTokens.textPrimary)
                Text(transaction.date)
                    .bmTypography(TypographyTokens.caption)
                    .foregroundColor(ColorTokens.textTertiary)
            }
        }
        .padding(.vertical, SpacingTokens.sm)
    }

    private struct MonthSection {
        let month: String
        let transactions: [GroupTransaction]
    }

    private func groupedByMonth() -> [MonthSection] {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd"

        let displayFormatter = DateFormatter()
        displayFormatter.dateFormat = "MMMM yyyy"

        var sections: [String: [GroupTransaction]] = [:]
        var sortKeys: [String: Date] = [:]

        for transaction in viewModel.transactions {
            if let date = dateFormatter.date(from: transaction.date) {
                let key = displayFormatter.string(from: date)
                sections[key, default: []].append(transaction)
                if sortKeys[key] == nil { sortKeys[key] = date }
            }
        }

        return sections
            .map { MonthSection(month: $0.key, transactions: $0.value) }
            .sorted { (sortKeys[$0.month] ?? Date()) > (sortKeys[$1.month] ?? Date()) }
    }
}
