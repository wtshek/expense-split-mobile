import Testing
import Foundation
import SwiftUI
@testable import splitwise_2_0

struct BMTabBarTests {

    // MARK: - Config Values

    @Test func configHeight() {
        #expect(BMTabBarConfig.height == 83.0)
    }

    @Test func configFabSize() {
        #expect(BMTabBarConfig.fabSize == 56.0)
    }

    @Test func configFabOffset() {
        #expect(BMTabBarConfig.fabOffset == -28.0)
    }

    @Test func configFabBorderRadius() {
        #expect(BMTabBarConfig.fabBorderRadius == BorderRadiusTokens.lg)
    }

    @Test func configFabBackgroundColor() {
        #expect(BMTabBarConfig.fabBackgroundColor == ColorTokens.gray900)
    }

    @Test func configFabIconColor() {
        #expect(BMTabBarConfig.fabIconColor == ColorTokens.white)
    }

    @Test func configFabIconSize() {
        #expect(BMTabBarConfig.fabIconSize == IconTokens.md)
    }

    @Test func configSelectedColor() {
        #expect(BMTabBarConfig.selectedColor == ColorTokens.textPrimary)
    }

    @Test func configUnselectedColor() {
        #expect(BMTabBarConfig.unselectedColor == ColorTokens.textTertiary)
    }

    @Test func configIconSize() {
        #expect(BMTabBarConfig.iconSize == IconTokens.md)
    }

    @Test func configLabelSpacing() {
        #expect(BMTabBarConfig.labelSpacing == SpacingTokens.xs)
    }

    // MARK: - Tab Bar Item

    @Test func tabBarItemProperties() {
        let item = BMTabBarItem(id: "home", icon: "house.fill", label: "Home")
        #expect(item.id == "home")
        #expect(item.icon == "house.fill")
        #expect(item.label == "Home")
    }

    @Test func tabBarItemEquality() {
        let item1 = BMTabBarItem(id: "home", icon: "house.fill", label: "Home")
        let item2 = BMTabBarItem(id: "home", icon: "house.fill", label: "Home")
        #expect(item1 == item2)
    }

    @Test func tabBarItemInequality() {
        let item1 = BMTabBarItem(id: "home", icon: "house.fill", label: "Home")
        let item2 = BMTabBarItem(id: "stats", icon: "chart.bar.fill", label: "Stats")
        #expect(item1 != item2)
    }

    // MARK: - Default Tab Items

    @Test func defaultTabItemsCount() {
        #expect(BMTabBarItem.defaultItems.count == 5)
    }

    @Test func defaultTabItemsOrder() {
        let items = BMTabBarItem.defaultItems
        #expect(items[0].id == "home")
        #expect(items[1].id == "stats")
        #expect(items[2].id == "addExpense")
        #expect(items[3].id == "groups")
        #expect(items[4].id == "settings")
    }

    @Test func defaultTabItemsIcons() {
        let items = BMTabBarItem.defaultItems
        #expect(items[0].icon == "house.fill")
        #expect(items[1].icon == "chart.bar.fill")
        #expect(items[2].icon == "plus")
        #expect(items[3].icon == "person.2.fill")
        #expect(items[4].icon == "gearshape")
    }

    @Test func defaultTabItemsLabels() {
        let items = BMTabBarItem.defaultItems
        #expect(items[0].label == "Home")
        #expect(items[1].label == "Stats")
        #expect(items[2].label == "Add")
        #expect(items[3].label == "Groups")
        #expect(items[4].label == "Settings")
    }

    @Test func addExpenseIsHighlightedItem() {
        #expect(BMTabBarItem.highlightedItemId == "addExpense")
    }
}
