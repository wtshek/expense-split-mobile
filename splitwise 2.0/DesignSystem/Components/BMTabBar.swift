import SwiftUI

enum BMTabBarConfig {
    static let height: CGFloat = 83
    static let fabSize: CGFloat = 56
    static let fabOffset: CGFloat = -28
}

struct BMTabBarItem: Identifiable, Equatable {
    let id: String
    let icon: String
    let label: String
}

struct BMTabBar: View {
    let items: [BMTabBarItem]
    @Binding var selectedItem: String
    let onFabTap: () -> Void

    var body: some View {
        ZStack {
            HStack {
                ForEach(items) { item in
                    Button {
                        selectedItem = item.id
                    } label: {
                        VStack(spacing: SpacingTokens.xs) {
                            Image(systemName: item.icon)
                                .font(.system(size: IconTokens.lg))
                            Text(item.label)
                                .font(TypographyTokens.caption.font)
                        }
                        .foregroundColor(
                            selectedItem == item.id
                                ? ColorTokens.primaryMain
                                : ColorTokens.textTertiary
                        )
                        .frame(maxWidth: .infinity)
                    }
                }
            }
            .padding(.top, SpacingTokens.sm)
            .frame(height: BMTabBarConfig.height)
            .background(ColorTokens.backgroundPrimary)

            Button(action: onFabTap) {
                Image(systemName: "plus")
                    .font(.system(size: IconTokens.md, weight: .bold))
                    .foregroundColor(ColorTokens.primaryContrast)
                    .frame(width: BMTabBarConfig.fabSize, height: BMTabBarConfig.fabSize)
                    .background(ColorTokens.primaryMain)
                    .clipShape(Circle())
                    .shadow(
                        color: ShadowTokens.button.color.opacity(ShadowTokens.button.opacity),
                        radius: ShadowTokens.button.blur / 2,
                        x: ShadowTokens.button.x,
                        y: ShadowTokens.button.y
                    )
            }
            .offset(y: BMTabBarConfig.fabOffset)
        }
    }
}
