import Testing
import Foundation
import SwiftUI
@testable import splitwise_2_0

struct PlainBackButtonTests {

    // MARK: - Config defaults

    @Test func defaultIconName() {
        let config = PlainBackButtonConfig.default
        #expect(config.iconName == "chevron.left")
    }

    @Test func defaultIconSize() {
        let config = PlainBackButtonConfig.default
        #expect(config.iconSize == 18)
    }

    @Test func defaultIconWeight() {
        let config = PlainBackButtonConfig.default
        #expect(config.iconWeight == .semibold)
    }

    @Test func defaultForegroundColor() {
        let config = PlainBackButtonConfig.default
        #expect(config.foregroundColor == ColorTokens.textPrimary)
    }

    @Test func defaultAccessibilityId() {
        let config = PlainBackButtonConfig.default
        #expect(config.accessibilityId == "back_button")
    }

    // MARK: - Custom accessibility ID

    @Test func customAccessibilityId() {
        let config = PlainBackButtonConfig(accessibilityId: "addexpense_back_button")
        #expect(config.accessibilityId == "addexpense_back_button")
    }

    @Test func customAccessibilityIdPreservesOtherDefaults() {
        let config = PlainBackButtonConfig(accessibilityId: "custom_back")
        #expect(config.iconName == "chevron.left")
        #expect(config.iconSize == 18)
        #expect(config.iconWeight == .semibold)
        #expect(config.foregroundColor == ColorTokens.textPrimary)
    }
}
