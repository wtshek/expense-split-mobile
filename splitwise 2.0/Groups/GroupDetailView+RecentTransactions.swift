import SwiftUI

extension GroupDetailView {

    var recentTransactionsSection: some View {
        VStack(alignment: .leading, spacing: SpacingTokens.md) {
            HStack {
                Text("Recent Transactions")
                    .bmTypography(TypographyTokens.headlineSmall)
                    .foregroundColor(ColorTokens.textPrimary)
                Spacer()
                if let detail = viewModel.groupDetail, !detail.recentTransactions.isEmpty {
                    NavigationLink {
                        GroupTransactionsView(
                            groupId: groupId,
                            authViewModel: authViewModel,
                            members: detail.members
                        )
                    } label: {
                        Text("See All")
                            .bmTypography(TypographyTokens.labelMedium)
                            .foregroundColor(ColorTokens.primaryMain)
                    }
                }
            }

            if let detail = viewModel.groupDetail {
                if detail.recentTransactions.isEmpty {
                    Text("No transactions yet")
                        .bmTypography(TypographyTokens.bodyMedium)
                        .foregroundColor(ColorTokens.textTertiary)
                        .frame(maxWidth: .infinity, alignment: .center)
                        .padding(.vertical, SpacingTokens.lg)
                } else {
                    ForEach(detail.recentTransactions) { transaction in
                        transactionRow(transaction)
                    }
                }
            }
        }
        .padding(SpacingTokens.lg)
        .background(ColorTokens.backgroundSecondary)
        .cornerRadius(BorderRadiusTokens.lg)
    }

    func transactionRow(_ transaction: GroupTransaction) -> some View {
        HStack(spacing: SpacingTokens.md) {
            Image(systemName: "dollarsign.circle.fill")
                .font(.system(size: IconTokens.sm))
                .foregroundColor(ColorTokens.primaryMain)

            VStack(alignment: .leading, spacing: SpacingTokens.xxs) {
                Text(transaction.description)
                    .bmTypography(TypographyTokens.labelMedium)
                    .foregroundColor(ColorTokens.textPrimary)
                Text(transaction.paidByName)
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
    }
}
