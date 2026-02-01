import Testing
import Foundation
@testable import splitwise_2_0

struct SpacingTokensTests {

    @Test func xxs() { #expect(SpacingTokens.xxs == 2) }
    @Test func xs() { #expect(SpacingTokens.xs == 4) }
    @Test func sm() { #expect(SpacingTokens.sm == 8) }
    @Test func md() { #expect(SpacingTokens.md == 12) }
    @Test func lg() { #expect(SpacingTokens.lg == 16) }
    @Test func xl() { #expect(SpacingTokens.xl == 20) }
    @Test func xxl() { #expect(SpacingTokens.xxl == 24) }
    @Test func xxxl() { #expect(SpacingTokens.xxxl == 32) }
    @Test func xxxxl() { #expect(SpacingTokens.xxxxl == 40) }
    @Test func section() { #expect(SpacingTokens.section == 48) }
}
