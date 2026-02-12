import SwiftUI

enum BMTabBarConfig {
    static let height: CGFloat = 83
    static let fabSize: CGFloat = 56
    static let fabOffset: CGFloat = -28
    static let fabBorderRadius: CGFloat = BorderRadiusTokens.lg
    static let fabBackgroundColor: Color = ColorTokens.gray900
    static let fabIconColor: Color = ColorTokens.white
    static let fabIconSize: CGFloat = IconTokens.md
    static let selectedColor: Color = ColorTokens.textPrimary
    static let unselectedColor: Color = ColorTokens.textTertiary
    static let iconSize: CGFloat = IconTokens.md
    static let labelSpacing: CGFloat = SpacingTokens.xs
}

struct BMTabBarItem: Identifiable, Equatable {
    let id: String
    let icon: String
    let label: String

    static let highlightedItemId = "addExpense"

    static let defaultItems: [BMTabBarItem] = [
        BMTabBarItem(id: "home", icon: "house.fill", label: "Home"),
        BMTabBarItem(id: "stats", icon: "chart.bar.fill", label: "Stats"),
        BMTabBarItem(id: "addExpense", icon: "plus", label: "Add"),
        BMTabBarItem(id: "groups", icon: "person.2.fill", label: "Groups"),
        BMTabBarItem(id: "settings", icon: "gearshape", label: "Settings"),
    ]
}

struct BMTabBar: View {
    let items: [BMTabBarItem]
    @Binding var selectedItem: String
    let onAddExpenseTap: () -> Void

    init(
        items: [BMTabBarItem] = BMTabBarItem.defaultItems,
        selectedItem: Binding<String>,
        onAddExpenseTap: @escaping () -> Void
    ) {
        self.items = items
        self._selectedItem = selectedItem
        self.onAddExpenseTap = onAddExpenseTap
    }

    var body: some View {
        HStack(spacing: 0) {
            ForEach(items) { item in
                if item.id == BMTabBarItem.highlightedItemId {
                    highlightedTab(item: item)
                } else {
                    regularTab(item: item)
                }
            }
        }
        .padding(.top, SpacingTokens.sm)
        .frame(height: BMTabBarConfig.height)
        .background(ColorTokens.backgroundPrimary)
        .bmShadow(ShadowTokens.md)
    }

    private func regularTab(item: BMTabBarItem) -> some View {
        Button {
            selectedItem = item.id
        } label: {
            VStack(spacing: BMTabBarConfig.labelSpacing) {
                Image(systemName: item.icon)
                    .font(.system(size: BMTabBarConfig.iconSize))
                Text(item.label)
                    .bmTypography(TypographyTokens.caption)
            }
            .foregroundColor(
                selectedItem == item.id
                    ? BMTabBarConfig.selectedColor
                    : BMTabBarConfig.unselectedColor
            )
            .frame(maxWidth: .infinity)
        }
        .accessibilityIdentifier("tab_\(item.id)_button")
    }

    private func highlightedTab(item: BMTabBarItem) -> some View {
        Button(action: onAddExpenseTap) {
            VStack(spacing: BMTabBarConfig.labelSpacing) {
                Image(systemName: item.icon)
                    .font(.system(size: BMTabBarConfig.fabIconSize, weight: .bold))
                    .foregroundColor(BMTabBarConfig.fabIconColor)
                    .frame(width: BMTabBarConfig.fabSize, height: BMTabBarConfig.fabSize)
                    .background(BMTabBarConfig.fabBackgroundColor)
                    .clipShape(RoundedRectangle(cornerRadius: BMTabBarConfig.fabBorderRadius))
                    .bmShadow(ShadowTokens.md)
                    .offset(y: BMTabBarConfig.fabOffset)

                Text(item.label)
                    .bmTypography(TypographyTokens.caption)
                    .foregroundColor(BMTabBarConfig.unselectedColor)
                    .offset(y: BMTabBarConfig.fabOffset)
            }
            .frame(maxWidth: .infinity)
        }
        .accessibilityIdentifier("tab_\(item.id)_button")
    }
}

#Preview {
    @Previewable @State var selected = "home"
    VStack {
        Spacer()
        BMTabBar(selectedItem: $selected, onAddExpenseTap: {})
    }
}
