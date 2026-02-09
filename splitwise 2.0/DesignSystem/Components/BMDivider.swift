import SwiftUI

enum BMDividerConfig {
    static let lineHeight: CGFloat = 1
    static let spacing: CGFloat = SpacingTokens.md
}

struct BMDivider: View {
    let text: String

    var body: some View {
        HStack(spacing: BMDividerConfig.spacing) {
            Rectangle()
                .fill(ColorTokens.gray200)
                .frame(height: BMDividerConfig.lineHeight)

            Text(text)
                .font(TypographyTokens.bodySmall.font)
                .tracking(TypographyTokens.bodySmall.tracking)
                .foregroundColor(ColorTokens.textSecondary)
                .fixedSize()

            Rectangle()
                .fill(ColorTokens.gray200)
                .frame(height: BMDividerConfig.lineHeight)
        }
    }
}

#Preview {
    BMDivider(text: "or continue with")
        .padding()
}
