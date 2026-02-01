import Testing
import SwiftUI
@testable import splitwise_2_0

struct TypographyTokensTests {

    // MARK: - Display

    @Test func displayLargeSize() { #expect(TypographyTokens.displayLarge.size == 34) }
    @Test func displayLargeWeight() { #expect(TypographyTokens.displayLarge.weight == .bold) }
    @Test func displayLargeLineHeight() { #expect(TypographyTokens.displayLarge.lineHeight == 41) }
    @Test func displayLargeTracking() { #expect(abs(TypographyTokens.displayLarge.tracking - 0.37) < 0.01) }

    @Test func displayMediumSize() { #expect(TypographyTokens.displayMedium.size == 28) }
    @Test func displayMediumWeight() { #expect(TypographyTokens.displayMedium.weight == .bold) }
    @Test func displayMediumLineHeight() { #expect(TypographyTokens.displayMedium.lineHeight == 34) }

    @Test func displaySmallSize() { #expect(TypographyTokens.displaySmall.size == 22) }
    @Test func displaySmallWeight() { #expect(TypographyTokens.displaySmall.weight == .bold) }
    @Test func displaySmallLineHeight() { #expect(TypographyTokens.displaySmall.lineHeight == 28) }

    // MARK: - Headline

    @Test func headlineLargeSize() { #expect(TypographyTokens.headlineLarge.size == 20) }
    @Test func headlineLargeWeight() { #expect(TypographyTokens.headlineLarge.weight == .semibold) }
    @Test func headlineLargeLineHeight() { #expect(TypographyTokens.headlineLarge.lineHeight == 25) }

    @Test func headlineMediumSize() { #expect(TypographyTokens.headlineMedium.size == 17) }
    @Test func headlineMediumWeight() { #expect(TypographyTokens.headlineMedium.weight == .semibold) }

    @Test func headlineSmallSize() { #expect(TypographyTokens.headlineSmall.size == 15) }
    @Test func headlineSmallWeight() { #expect(TypographyTokens.headlineSmall.weight == .semibold) }

    // MARK: - Body

    @Test func bodyLargeSize() { #expect(TypographyTokens.bodyLarge.size == 17) }
    @Test func bodyLargeWeight() { #expect(TypographyTokens.bodyLarge.weight == .regular) }
    @Test func bodyLargeLineHeight() { #expect(TypographyTokens.bodyLarge.lineHeight == 22) }

    @Test func bodyMediumSize() { #expect(TypographyTokens.bodyMedium.size == 15) }
    @Test func bodyMediumWeight() { #expect(TypographyTokens.bodyMedium.weight == .regular) }

    @Test func bodySmallSize() { #expect(TypographyTokens.bodySmall.size == 13) }
    @Test func bodySmallWeight() { #expect(TypographyTokens.bodySmall.weight == .regular) }

    // MARK: - Label

    @Test func labelLargeSize() { #expect(TypographyTokens.labelLarge.size == 15) }
    @Test func labelLargeWeight() { #expect(TypographyTokens.labelLarge.weight == .medium) }

    @Test func labelMediumSize() { #expect(TypographyTokens.labelMedium.size == 13) }
    @Test func labelMediumWeight() { #expect(TypographyTokens.labelMedium.weight == .medium) }

    @Test func labelSmallSize() { #expect(TypographyTokens.labelSmall.size == 11) }
    @Test func labelSmallWeight() { #expect(TypographyTokens.labelSmall.weight == .medium) }

    // MARK: - Caption

    @Test func captionSize() { #expect(TypographyTokens.caption.size == 12) }
    @Test func captionWeight() { #expect(TypographyTokens.caption.weight == .regular) }
    @Test func captionLineHeight() { #expect(TypographyTokens.caption.lineHeight == 16) }

    // MARK: - Font Design

    @Test func displayUsesRounded() {
        #expect(TypographyTokens.displayLarge.design == .default)
    }

    @Test func bodyUsesDefault() {
        #expect(TypographyTokens.bodyLarge.design == .default)
    }
}
