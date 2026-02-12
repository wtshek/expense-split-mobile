import SwiftUI

struct StatsView: View {
    var body: some View {
        NavigationStack {
            VStack {
                Spacer()
                Image(systemName: "chart.bar.fill")
                    .font(.system(size: IconTokens.xl))
                    .foregroundColor(ColorTokens.textTertiary)
                Text("Stats")
                    .bmTypography(TypographyTokens.headlineMedium)
                    .foregroundColor(ColorTokens.textSecondary)
                Text("Coming soon")
                    .bmTypography(TypographyTokens.bodyMedium)
                    .foregroundColor(ColorTokens.textTertiary)
                Spacer()
            }
            .frame(maxWidth: .infinity)
            .background(ColorTokens.backgroundPrimary)
            .accessibilityIdentifier("stats_view")
            .navigationTitle("Stats")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

#Preview {
    StatsView()
}
