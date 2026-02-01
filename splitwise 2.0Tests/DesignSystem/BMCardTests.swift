import Testing
import Foundation
import SwiftUI
@testable import splitwise_2_0

struct BMCardTests {

    @Test func balanceStyleExists() {
        let style = BMCardStyle.balance
        #expect(style == .balance)
    }

    @Test func transactionStyleExists() {
        let style = BMCardStyle.transaction
        #expect(style == .transaction)
    }

    @Test func balanceStyleConfig() {
        let config = BMCardStyle.balance.config
        #expect(config.borderRadius == BorderRadiusTokens.xl)
        #expect(config.padding == SpacingTokens.xl)
    }

    @Test func transactionStyleConfig() {
        let config = BMCardStyle.transaction.config
        #expect(config.borderRadius == BorderRadiusTokens.md)
        #expect(config.padding == SpacingTokens.lg)
        #expect(config.borderWidth == 1)
    }
}
