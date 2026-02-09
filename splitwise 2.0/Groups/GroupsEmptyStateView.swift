import SwiftUI

struct GroupsEmptyStateView: View {
    var onCreateGroup: () -> Void

    var body: some View {
        VStack(spacing: SpacingTokens.lg) {
            Spacer()
            Image(systemName: "person.2.fill")
                .font(.system(size: IconTokens.xl))
                .foregroundColor(ColorTokens.textTertiary)
            Text("No groups yet")
                .bmTypography(TypographyTokens.headlineMedium)
                .foregroundColor(ColorTokens.textSecondary)
            Text("Create a group to start splitting expenses")
                .bmTypography(TypographyTokens.bodyMedium)
                .foregroundColor(ColorTokens.textTertiary)
                .multilineTextAlignment(.center)
            BMButton("Create Group", style: .primary) {
                onCreateGroup()
            }
            .padding(.horizontal, SpacingTokens.xxl)
            Spacer()
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, SpacingTokens.xl)
    }
}

#Preview {
    GroupsEmptyStateView(onCreateGroup: {})
}
