import Testing
import Foundation
import SwiftUI
@testable import splitwise_2_0

struct BMDividerTests {

    @Test func configLineHeight() {
        #expect(BMDividerConfig.lineHeight == 1)
    }

    @Test func configSpacing() {
        #expect(BMDividerConfig.spacing == SpacingTokens.md)
    }
}
