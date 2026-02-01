import Testing
import Foundation
import SwiftUI
@testable import splitwise_2_0

struct BMSelectFieldTests {

    @Test func configBorderRadius() {
        #expect(BMSelectFieldConfig.borderRadius == BorderRadiusTokens.md)
    }

    @Test func configPaddingVertical() {
        #expect(BMSelectFieldConfig.paddingVertical == SpacingTokens.md)
    }

    @Test func configPaddingHorizontal() {
        #expect(BMSelectFieldConfig.paddingHorizontal == SpacingTokens.lg)
    }

    @Test func configBorderWidth() {
        #expect(BMSelectFieldConfig.borderWidth == 1.0)
    }

    @Test func initializesWithLabel() {
        let field = BMSelectField(label: "Category", value: "Other", action: {})
        #expect(field.label == "Category")
    }

    @Test func initializesWithValue() {
        let field = BMSelectField(label: "Category", value: "Other", action: {})
        #expect(field.value == "Other")
    }
}
