import Testing
import Foundation
@testable import splitwise_2_0

struct BorderRadiusTokensTests {

    @Test func none() { #expect(BorderRadiusTokens.none == 0) }
    @Test func xs() { #expect(BorderRadiusTokens.xs == 4) }
    @Test func sm() { #expect(BorderRadiusTokens.sm == 8) }
    @Test func md() { #expect(BorderRadiusTokens.md == 12) }
    @Test func lg() { #expect(BorderRadiusTokens.lg == 16) }
    @Test func xl() { #expect(BorderRadiusTokens.xl == 20) }
    @Test func xxl() { #expect(BorderRadiusTokens.xxl == 24) }
    @Test func full() { #expect(BorderRadiusTokens.full == 9999) }
}
