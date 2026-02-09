import SwiftUI

struct BMButtonStyleConfig {
    let backgroundColor: Color
    let foregroundColor: Color
    let borderRadius: CGFloat
    let borderWidth: CGFloat
    let borderColor: Color
    let shadow: BMShadow?
}

enum BMButtonStyle: Equatable {
    case primary
    case secondary
    case outline

    var config: BMButtonStyleConfig {
        switch self {
        case .primary:
            return BMButtonStyleConfig(
                backgroundColor: ColorTokens.primaryMain,
                foregroundColor: ColorTokens.primaryContrast,
                borderRadius: BorderRadiusTokens.xl,
                borderWidth: 0,
                borderColor: .clear,
                shadow: ShadowTokens.button
            )
        case .secondary:
            return BMButtonStyleConfig(
                backgroundColor: ColorTokens.backgroundSecondary,
                foregroundColor: ColorTokens.textPrimary,
                borderRadius: BorderRadiusTokens.xl,
                borderWidth: 0,
                borderColor: .clear,
                shadow: nil
            )
        case .outline:
            return BMButtonStyleConfig(
                backgroundColor: .clear,
                foregroundColor: ColorTokens.primaryMain,
                borderRadius: BorderRadiusTokens.xl,
                borderWidth: 2,
                borderColor: ColorTokens.primaryMain,
                shadow: nil
            )
        }
    }
}

struct BMButton: View {
    let title: String
    let style: BMButtonStyle
    let action: () -> Void

    init(_ title: String, style: BMButtonStyle, action: @escaping () -> Void) {
        self.title = title
        self.style = style
        self.action = action
    }

    var body: some View {
        let config = style.config
        Button(action: action) {
            Text(title)
                .font(TypographyTokens.labelLarge.font)
                .tracking(TypographyTokens.labelLarge.tracking)
                .foregroundColor(config.foregroundColor)
                .frame(maxWidth: .infinity)
                .padding(.vertical, SpacingTokens.lg)
                .padding(.horizontal, SpacingTokens.xxl)
                .background(config.backgroundColor)
                .cornerRadius(config.borderRadius)
                .overlay(
                    RoundedRectangle(cornerRadius: config.borderRadius)
                        .stroke(config.borderColor, lineWidth: config.borderWidth)
                )
        }
        .shadow(
            color: config.shadow?.color.opacity(config.shadow?.opacity ?? 0) ?? .clear,
            radius: (config.shadow?.blur ?? 0) / 2,
            x: config.shadow?.x ?? 0,
            y: config.shadow?.y ?? 0
        )
    }
}

#Preview {
    VStack(spacing: 16) {
        BMButton("Primary", style: .primary) {}
        BMButton("Secondary", style: .secondary) {}
        BMButton("Outline", style: .outline) {}
    }
    .padding()
}
