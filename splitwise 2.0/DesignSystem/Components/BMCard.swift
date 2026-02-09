import SwiftUI

struct BMCardStyleConfig {
    let backgroundColor: Color
    let foregroundColor: Color
    let borderRadius: CGFloat
    let padding: CGFloat
    let borderWidth: CGFloat
    let borderColor: Color
    let shadow: BMShadow?
}

enum BMCardStyle: Equatable {
    case balance
    case transaction

    var config: BMCardStyleConfig {
        switch self {
        case .balance:
            return BMCardStyleConfig(
                backgroundColor: ColorTokens.primaryMain,
                foregroundColor: ColorTokens.primaryContrast,
                borderRadius: BorderRadiusTokens.xl,
                padding: SpacingTokens.xl,
                borderWidth: 0,
                borderColor: .clear,
                shadow: ShadowTokens.md
            )
        case .transaction:
            return BMCardStyleConfig(
                backgroundColor: ColorTokens.backgroundSecondary,
                foregroundColor: ColorTokens.textPrimary,
                borderRadius: BorderRadiusTokens.md,
                padding: SpacingTokens.lg,
                borderWidth: 1,
                borderColor: ColorTokens.gray200,
                shadow: nil
            )
        }
    }
}

struct BMCard<Content: View>: View {
    let style: BMCardStyle
    let content: Content

    init(style: BMCardStyle, @ViewBuilder content: () -> Content) {
        self.style = style
        self.content = content()
    }

    var body: some View {
        let config = style.config
        content
            .foregroundColor(config.foregroundColor)
            .padding(config.padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(config.backgroundColor)
            .cornerRadius(config.borderRadius)
            .overlay(
                RoundedRectangle(cornerRadius: config.borderRadius)
                    .stroke(config.borderColor, lineWidth: config.borderWidth)
            )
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
        BMCard(style: .balance) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Total Balance")
                    .font(.caption)
                Text("$1,250.00")
                    .font(.title2.bold())
            }
        }
        BMCard(style: .transaction) {
            HStack {
                Text("Coffee with friends")
                Spacer()
                Text("$4.50")
                    .fontWeight(.semibold)
            }
        }
    }
    .padding()
}
