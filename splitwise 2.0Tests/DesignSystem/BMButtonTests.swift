import Testing
import Foundation
import SwiftUI
@testable import splitwise_2_0

struct BMButtonTests {

    @Test func primaryStyleExists() {
        let style = BMButtonStyle.primary
        #expect(style == .primary)
    }

    @Test func secondaryStyleExists() {
        let style = BMButtonStyle.secondary
        #expect(style == .secondary)
    }

    @Test func outlineStyleExists() {
        let style = BMButtonStyle.outline
        #expect(style == .outline)
    }

    @Test func buttonInitializesWithTitle() {
        let button = BMButton("Save", style: .primary, action: {})
        #expect(button.title == "Save")
    }

    @Test func buttonInitializesWithStyle() {
        let button = BMButton("Save", style: .secondary, action: {})
        #expect(button.style == .secondary)
    }

    @Test func primaryStyleConfig() {
        let config = BMButtonStyle.primary.config
        #expect(config.borderRadius == BorderRadiusTokens.xl)
    }

    @Test func secondaryStyleConfig() {
        let config = BMButtonStyle.secondary.config
        #expect(config.borderRadius == BorderRadiusTokens.xl)
    }

    @Test func outlineStyleConfig() {
        let config = BMButtonStyle.outline.config
        #expect(config.borderRadius == BorderRadiusTokens.xl)
        #expect(config.borderWidth == 2)
    }
}
