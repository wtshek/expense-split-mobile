import Testing
import Foundation
@testable import splitwise_2_0

struct AnimationTokensTests {

    @Test func instantDuration() { #expect(AnimationTokens.Duration.instant == 0.1) }
    @Test func fastDuration() { #expect(AnimationTokens.Duration.fast == 0.2) }
    @Test func normalDuration() { #expect(AnimationTokens.Duration.normal == 0.3) }
    @Test func slowDuration() { #expect(AnimationTokens.Duration.slow == 0.5) }
}
