import SwiftUI

extension GroupDetailView {

    var memberBalancesSection: some View {
        VStack(alignment: .leading, spacing: SpacingTokens.md) {
            Text("Balances")
                .bmTypography(TypographyTokens.headlineSmall)
                .foregroundColor(ColorTokens.textPrimary)

            if !viewModel.membersWhoOweYou.isEmpty {
                ForEach(viewModel.membersWhoOweYou) { member in
                    memberBalanceRow(member: member, color: ColorTokens.income)
                }
            }

            if !viewModel.membersYouOwe.isEmpty {
                ForEach(viewModel.membersYouOwe) { member in
                    memberBalanceRow(member: member, color: ColorTokens.expense)
                }
            }

            if !viewModel.settledMembers.isEmpty {
                ForEach(viewModel.settledMembers) { member in
                    memberBalanceRow(member: member, color: ColorTokens.neutral)
                }
            }
        }
        .padding(SpacingTokens.lg)
        .background(ColorTokens.backgroundSecondary)
        .cornerRadius(BorderRadiusTokens.lg)
    }

    private func memberBalanceRow(member: MemberBalance, color: Color) -> some View {
        HStack(spacing: SpacingTokens.md) {
            Circle()
                .fill(ColorTokens.gray300)
                .frame(width: 32, height: 32)
                .overlay(
                    Text(String((member.displayName ?? "?").prefix(1)).uppercased())
                        .bmTypography(TypographyTokens.labelMedium)
                        .foregroundColor(ColorTokens.textSecondary)
                )

            Text(member.displayName ?? "Unknown")
                .bmTypography(TypographyTokens.bodyMedium)
                .foregroundColor(ColorTokens.textPrimary)

            Spacer()

            Text(formattedBalance(abs(member.balanceWithUser)))
                .bmTypography(TypographyTokens.headlineSmall)
                .foregroundColor(color)
        }
    }
}
