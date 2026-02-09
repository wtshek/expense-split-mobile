import SwiftUI

extension GroupTransactionsView {

    var filterBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: SpacingTokens.sm) {
                filterPill(label: "Everyone", isSelected: viewModel.selectedPayerId == nil) {
                    Task { await viewModel.applyFilter(category: viewModel.selectedCategory, payerId: nil) }
                }

                filterPill(
                    label: "You",
                    isSelected: viewModel.selectedPayerId == viewModel.currentUserId
                ) {
                    Task { await viewModel.applyFilter(category: viewModel.selectedCategory, payerId: viewModel.currentUserId) }
                }

                ForEach(viewModel.members) { member in
                    filterPill(
                        label: member.displayName ?? "Unknown",
                        isSelected: viewModel.selectedPayerId == member.userId.uuidString
                    ) {
                        Task { await viewModel.applyFilter(category: viewModel.selectedCategory, payerId: member.userId.uuidString) }
                    }
                }
            }
            .padding(.horizontal, SpacingTokens.xl)
            .padding(.vertical, SpacingTokens.md)
        }
    }

    private func filterPill(label: String, isSelected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(label)
                .bmTypography(TypographyTokens.labelSmall)
                .foregroundColor(isSelected ? ColorTokens.primaryContrast : ColorTokens.textSecondary)
                .padding(.horizontal, SpacingTokens.md)
                .padding(.vertical, SpacingTokens.sm)
                .background(isSelected ? ColorTokens.primaryMain : ColorTokens.backgroundSecondary)
                .cornerRadius(BorderRadiusTokens.full)
        }
    }
}
