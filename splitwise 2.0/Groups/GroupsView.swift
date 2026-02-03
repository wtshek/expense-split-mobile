import SwiftUI

struct GroupsView: View {
    var body: some View {
        NavigationStack {
            VStack {
                Spacer()
                Image(systemName: "person.2.fill")
                    .font(.system(size: IconTokens.xl))
                    .foregroundColor(ColorTokens.textTertiary)
                Text("Groups")
                    .bmTypography(TypographyTokens.headlineMedium)
                    .foregroundColor(ColorTokens.textSecondary)
                Text("Coming soon")
                    .bmTypography(TypographyTokens.bodyMedium)
                    .foregroundColor(ColorTokens.textTertiary)
                Spacer()
            }
            .frame(maxWidth: .infinity)
            .background(ColorTokens.backgroundPrimary)
            .navigationTitle("Groups")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}
