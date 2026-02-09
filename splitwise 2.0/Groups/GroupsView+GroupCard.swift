import SwiftUI

extension GroupsView {

    func groupCard(_ group: GroupWithBalance) -> some View {
        NavigationLink {
            GroupDetailView(groupId: group.id.uuidString, authViewModel: authViewModel)
        } label: {
            HStack(spacing: SpacingTokens.md) {
                VStack(alignment: .leading, spacing: SpacingTokens.xxs) {
                    Text(group.name)
                        .bmTypography(TypographyTokens.headlineSmall)
                        .foregroundColor(ColorTokens.textPrimary)
                    Text("\(group.memberCount) members")
                        .bmTypography(TypographyTokens.bodySmall)
                        .foregroundColor(ColorTokens.textTertiary)
                }

                Spacer()

                VStack(alignment: .trailing, spacing: SpacingTokens.xxs) {
                    Text(formattedBalance(abs(group.netBalance)))
                        .bmTypography(TypographyTokens.headlineSmall)
                        .foregroundColor(balanceColorForStatus(group.balanceStatus))
                    Text(balanceLabel(group.balanceStatus))
                        .bmTypography(TypographyTokens.caption)
                        .foregroundColor(balanceColorForStatus(group.balanceStatus))
                }
            }
            .padding(SpacingTokens.lg)
            .background(ColorTokens.backgroundSecondary)
            .cornerRadius(BorderRadiusTokens.md)
        }
        .buttonStyle(.plain)
    }

    private func balanceColorForStatus(_ status: BalanceStatus) -> Color {
        switch status {
        case .youAreOwed: return ColorTokens.income
        case .youOwe: return ColorTokens.expense
        case .settled: return ColorTokens.neutral
        }
    }

    private func balanceLabel(_ status: BalanceStatus) -> String {
        switch status {
        case .youAreOwed: return "you are owed"
        case .youOwe: return "you owe"
        case .settled: return "settled"
        }
    }
}
