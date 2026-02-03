import Testing
import Foundation
import SwiftUI
@testable import splitwise_2_0

struct BMSecureTextFieldTests {

    @Test func configBorderRadius() {
        #expect(BMSecureTextFieldConfig.borderRadius == BorderRadiusTokens.md)
    }

    @Test func configPaddingVertical() {
        #expect(BMSecureTextFieldConfig.paddingVertical == SpacingTokens.md)
    }

    @Test func configPaddingHorizontal() {
        #expect(BMSecureTextFieldConfig.paddingHorizontal == SpacingTokens.lg)
    }

    @Test func configBorderWidth() {
        #expect(BMSecureTextFieldConfig.borderWidth == 1.0)
    }

    @Test func configIconSize() {
        #expect(BMSecureTextFieldConfig.iconSize == IconTokens.md)
    }

    @Test func configErrorSpacing() {
        #expect(BMSecureTextFieldConfig.errorSpacing == SpacingTokens.xs)
    }
}
