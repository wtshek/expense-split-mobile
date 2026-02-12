import SwiftUI

struct SettingsView: View {
    @ObservedObject var authViewModel: AuthViewModel

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                NavigationLink(destination: ManageCategoriesView(currentUserId: authViewModel.currentUser?.idString ?? "")) {
                    HStack {
                        Text("Manage Categories")
                            .font(TypographyTokens.bodyLarge.font)
                            .tracking(TypographyTokens.bodyLarge.tracking)
                            .foregroundColor(ColorTokens.textPrimary)

                        Spacer()

                        Image(systemName: "chevron.right")
                            .font(.system(size: IconTokens.sm))
                            .foregroundColor(ColorTokens.textTertiary)
                    }
                    .padding(.vertical, SpacingTokens.md)
                    .padding(.horizontal, SpacingTokens.lg)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)

                Divider()
                    .background(ColorTokens.gray200)
                    .padding(.leading, SpacingTokens.lg)

                BMButton("Log Out", style: .primary) {
                    Task {
                        await authViewModel.signOut()
                    }
                }
                .padding(.horizontal, SpacingTokens.lg)

                Spacer()
            }
            .accessibilityIdentifier("settings_view")
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(ColorTokens.backgroundPrimary)
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

#Preview {
    SettingsView(authViewModel: AuthViewModel(authService: MockAuthService()))
}
