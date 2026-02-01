import Testing
import SwiftUI
import UIKit
@testable import splitwise_2_0

struct ColorTokensTests {

    // MARK: - Helper

    private func assertColor(_ color: Color, red: Double, green: Double, blue: Double) {
        let uiColor = UIColor(color)
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        uiColor.getRed(&r, green: &g, blue: &b, alpha: &a)
        #expect(abs(r - red) < 0.01, "Red: expected \(red), got \(r)")
        #expect(abs(g - green) < 0.01, "Green: expected \(green), got \(g)")
        #expect(abs(b - blue) < 0.01, "Blue: expected \(blue), got \(b)")
    }

    // MARK: - Primary Brand

    @Test func primaryMain() {
        assertColor(ColorTokens.primaryMain, red: 0, green: 214.0/255, blue: 50.0/255)
    }

    @Test func primaryLight() {
        assertColor(ColorTokens.primaryLight, red: 52.0/255, green: 232.0/255, blue: 92.0/255)
    }

    @Test func primaryDark() {
        assertColor(ColorTokens.primaryDark, red: 0, green: 184.0/255, blue: 43.0/255)
    }

    @Test func primaryContrast() {
        assertColor(ColorTokens.primaryContrast, red: 1, green: 1, blue: 1)
    }

    // MARK: - Semantic

    @Test func success() {
        assertColor(ColorTokens.success, red: 0, green: 214.0/255, blue: 50.0/255)
    }

    @Test func error() {
        assertColor(ColorTokens.error, red: 255.0/255, green: 59.0/255, blue: 48.0/255)
    }

    @Test func warning() {
        assertColor(ColorTokens.warning, red: 255.0/255, green: 149.0/255, blue: 0)
    }

    @Test func info() {
        assertColor(ColorTokens.info, red: 0, green: 122.0/255, blue: 255.0/255)
    }

    // MARK: - Finance

    @Test func income() {
        assertColor(ColorTokens.income, red: 0, green: 214.0/255, blue: 50.0/255)
    }

    @Test func expense() {
        assertColor(ColorTokens.expense, red: 255.0/255, green: 59.0/255, blue: 48.0/255)
    }

    @Test func neutral() {
        assertColor(ColorTokens.neutral, red: 142.0/255, green: 142.0/255, blue: 147.0/255)
    }

    @Test func pending() {
        assertColor(ColorTokens.pending, red: 255.0/255, green: 149.0/255, blue: 0)
    }

    // MARK: - Neutrals

    @Test func white() {
        assertColor(ColorTokens.white, red: 1, green: 1, blue: 1)
    }

    @Test func gray50() {
        assertColor(ColorTokens.gray50, red: 249.0/255, green: 250.0/255, blue: 251.0/255)
    }

    @Test func gray100() {
        assertColor(ColorTokens.gray100, red: 245.0/255, green: 245.0/255, blue: 247.0/255)
    }

    @Test func gray200() {
        assertColor(ColorTokens.gray200, red: 229.0/255, green: 229.0/255, blue: 234.0/255)
    }

    @Test func gray300() {
        assertColor(ColorTokens.gray300, red: 209.0/255, green: 209.0/255, blue: 214.0/255)
    }

    @Test func gray400() {
        assertColor(ColorTokens.gray400, red: 174.0/255, green: 174.0/255, blue: 178.0/255)
    }

    @Test func gray500() {
        assertColor(ColorTokens.gray500, red: 142.0/255, green: 142.0/255, blue: 147.0/255)
    }

    @Test func gray600() {
        assertColor(ColorTokens.gray600, red: 107.0/255, green: 114.0/255, blue: 128.0/255)
    }

    @Test func gray700() {
        assertColor(ColorTokens.gray700, red: 72.0/255, green: 72.0/255, blue: 74.0/255)
    }

    @Test func gray800() {
        assertColor(ColorTokens.gray800, red: 44.0/255, green: 44.0/255, blue: 46.0/255)
    }

    @Test func gray900() {
        assertColor(ColorTokens.gray900, red: 28.0/255, green: 28.0/255, blue: 30.0/255)
    }

    @Test func black() {
        assertColor(ColorTokens.black, red: 0, green: 0, blue: 0)
    }

    // MARK: - Background & Surface

    @Test func backgroundPrimary() {
        assertColor(ColorTokens.backgroundPrimary, red: 1, green: 1, blue: 1)
    }

    @Test func backgroundSecondary() {
        assertColor(ColorTokens.backgroundSecondary, red: 245.0/255, green: 245.0/255, blue: 247.0/255)
    }

    @Test func backgroundTertiary() {
        assertColor(ColorTokens.backgroundTertiary, red: 229.0/255, green: 229.0/255, blue: 234.0/255)
    }

    // MARK: - Text

    @Test func textPrimary() {
        assertColor(ColorTokens.textPrimary, red: 0, green: 0, blue: 0)
    }

    @Test func textSecondary() {
        assertColor(ColorTokens.textSecondary, red: 107.0/255, green: 114.0/255, blue: 128.0/255)
    }

    @Test func textTertiary() {
        assertColor(ColorTokens.textTertiary, red: 142.0/255, green: 142.0/255, blue: 147.0/255)
    }

    @Test func textDisabled() {
        assertColor(ColorTokens.textDisabled, red: 174.0/255, green: 174.0/255, blue: 178.0/255)
    }

    @Test func textInverse() {
        assertColor(ColorTokens.textInverse, red: 1, green: 1, blue: 1)
    }

    // MARK: - Category Colors

    @Test func categoryFoodAndDining() {
        assertColor(ColorTokens.categoryFoodAndDining, red: 255.0/255, green: 107.0/255, blue: 107.0/255)
    }

    @Test func categoryTransportation() {
        assertColor(ColorTokens.categoryTransportation, red: 78.0/255, green: 205.0/255, blue: 196.0/255)
    }

    @Test func categoryShopping() {
        assertColor(ColorTokens.categoryShopping, red: 69.0/255, green: 183.0/255, blue: 209.0/255)
    }

    @Test func categoryEntertainment() {
        assertColor(ColorTokens.categoryEntertainment, red: 150.0/255, green: 206.0/255, blue: 180.0/255)
    }

    @Test func categoryBillsAndUtilities() {
        assertColor(ColorTokens.categoryBillsAndUtilities, red: 221.0/255, green: 160.0/255, blue: 221.0/255)
    }

    @Test func categoryHealth() {
        assertColor(ColorTokens.categoryHealth, red: 247.0/255, green: 220.0/255, blue: 111.0/255)
    }

    @Test func categoryTravel() {
        assertColor(ColorTokens.categoryTravel, red: 187.0/255, green: 143.0/255, blue: 206.0/255)
    }

    @Test func categoryOther() {
        assertColor(ColorTokens.categoryOther, red: 133.0/255, green: 146.0/255, blue: 158.0/255)
    }
}
