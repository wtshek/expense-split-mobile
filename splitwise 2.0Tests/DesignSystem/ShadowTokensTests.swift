import Testing
import Foundation
@testable import splitwise_2_0

struct ShadowTokensTests {

    @Test func smValues() {
        let s = ShadowTokens.sm
        #expect(s.x == 0)
        #expect(s.y == 1)
        #expect(s.blur == 2)
        #expect(abs(s.opacity - 0.05) < 0.001)
    }

    @Test func mdValues() {
        let s = ShadowTokens.md
        #expect(s.x == 0)
        #expect(s.y == 2)
        #expect(s.blur == 8)
        #expect(abs(s.opacity - 0.08) < 0.001)
    }

    @Test func lgValues() {
        let s = ShadowTokens.lg
        #expect(s.x == 0)
        #expect(s.y == 4)
        #expect(s.blur == 16)
        #expect(abs(s.opacity - 0.12) < 0.001)
    }

    @Test func xlValues() {
        let s = ShadowTokens.xl
        #expect(s.x == 0)
        #expect(s.y == 8)
        #expect(s.blur == 32)
        #expect(abs(s.opacity - 0.16) < 0.001)
    }

    @Test func cardValues() {
        let s = ShadowTokens.card
        #expect(s.x == 0)
        #expect(s.y == 2)
        #expect(s.blur == 12)
        #expect(abs(s.opacity - 0.06) < 0.001)
    }

    @Test func buttonValues() {
        let s = ShadowTokens.button
        #expect(s.x == 0)
        #expect(s.y == 4)
        #expect(s.blur == 12)
        #expect(abs(s.opacity - 0.3) < 0.001)
    }
}
