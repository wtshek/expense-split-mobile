import Testing
import Foundation
@testable import splitwise_2_0

struct IconTokensTests {

    @Test func xs() { #expect(IconTokens.xs == 16) }
    @Test func sm() { #expect(IconTokens.sm == 20) }
    @Test func md() { #expect(IconTokens.md == 24) }
    @Test func lg() { #expect(IconTokens.lg == 28) }
    @Test func xl() { #expect(IconTokens.xl == 32) }
    @Test func strokeWidth() { #expect(IconTokens.strokeWidth == 2) }
}
