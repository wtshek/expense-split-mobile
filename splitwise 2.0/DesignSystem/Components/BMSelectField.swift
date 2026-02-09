import SwiftUI

enum BMSelectFieldConfig {
    static let borderRadius: CGFloat = BorderRadiusTokens.md
    static let paddingVertical: CGFloat = SpacingTokens.md
    static let paddingHorizontal: CGFloat = SpacingTokens.lg
    static let borderWidth: CGFloat = 1
}

struct BMSelectField: View {
    let label: String
    let value: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack {
                Text(label)
                    .font(TypographyTokens.labelMedium.font)
                    .tracking(TypographyTokens.labelMedium.tracking)
                    .foregroundColor(ColorTokens.textSecondary)

                Spacer()

                Text(value)
                    .font(TypographyTokens.bodyLarge.font)
                    .tracking(TypographyTokens.bodyLarge.tracking)
                    .foregroundColor(ColorTokens.textPrimary)

                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(ColorTokens.textTertiary)
            }
            .padding(.vertical, BMSelectFieldConfig.paddingVertical)
            .padding(.horizontal, BMSelectFieldConfig.paddingHorizontal)
            .background(ColorTokens.backgroundSecondary)
            .cornerRadius(BMSelectFieldConfig.borderRadius)
            .overlay(
                RoundedRectangle(cornerRadius: BMSelectFieldConfig.borderRadius)
                    .stroke(ColorTokens.gray200, lineWidth: BMSelectFieldConfig.borderWidth)
            )
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    VStack(spacing: 16) {
        BMSelectField(label: "Category", value: "Food & Drinks") {}
        BMSelectField(label: "Group", value: "Apartment") {}
    }
    .padding()
}
