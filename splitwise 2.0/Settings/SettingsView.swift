import SwiftUI

struct SettingsView: View {
    @ObservedObject var authViewModel: AuthViewModel

    var body: some View {
        NavigationStack {
            VStack(spacing: SpacingTokens.lg) {
                Spacer()

                BMButton("Log Out", style: .primary) {
                    Task {
                        await authViewModel.signOut()
                    }
                }
                .padding(.horizontal, SpacingTokens.lg)

                Spacer()
            }
            .frame(maxWidth: .infinity)
            .background(ColorTokens.backgroundPrimary)
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}
