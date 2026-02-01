import Testing
import Foundation
import SwiftUI
@testable import splitwise_2_0

struct BMTabBarTests {

    @Test func configHeight() {
        #expect(BMTabBarConfig.height == 83.0)
    }

    @Test func configFabSize() {
        #expect(BMTabBarConfig.fabSize == 56.0)
    }

    @Test func configFabOffset() {
        #expect(BMTabBarConfig.fabOffset == -28.0)
    }
}
