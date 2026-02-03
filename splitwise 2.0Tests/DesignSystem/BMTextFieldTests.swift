import Testing
import Foundation
import SwiftUI
@testable import splitwise_2_0

struct BMTextFieldTests {

    @Test func configBorderRadius() {
        #expect(BMTextFieldConfig.borderRadius == BorderRadiusTokens.md)
    }

    @Test func configPaddingVertical() {
        #expect(BMTextFieldConfig.paddingVertical == SpacingTokens.md)
    }

    @Test func configPaddingHorizontal() {
        #expect(BMTextFieldConfig.paddingHorizontal == SpacingTokens.lg)
    }

    @Test func configBorderWidth() {
        #expect(BMTextFieldConfig.borderWidth == 1.0)
    }

    @Test func configTextColor() {
        #expect(BMTextFieldConfig.textColor == ColorTokens.textPrimary)
    }
}
