import SwiftUI

struct BMTypography {
    let size: CGFloat
    let weight: Font.Weight
    let lineHeight: CGFloat
    let tracking: CGFloat
    let design: Font.Design

    var font: Font {
        Font.system(size: size, weight: weight, design: design)
    }
}

enum TypographyTokens {

    // MARK: - Display

    static let displayLarge = BMTypography(
        size: 34, weight: .bold, lineHeight: 41, tracking: 0.37, design: .default
    )
    static let displayMedium = BMTypography(
        size: 28, weight: .bold, lineHeight: 34, tracking: 0.36, design: .default
    )
    static let displaySmall = BMTypography(
        size: 22, weight: .bold, lineHeight: 28, tracking: 0.35, design: .default
    )

    // MARK: - Headline

    static let headlineLarge = BMTypography(
        size: 20, weight: .semibold, lineHeight: 25, tracking: 0.38, design: .default
    )
    static let headlineMedium = BMTypography(
        size: 17, weight: .semibold, lineHeight: 22, tracking: -0.41, design: .default
    )
    static let headlineSmall = BMTypography(
        size: 15, weight: .semibold, lineHeight: 20, tracking: -0.24, design: .default
    )

    // MARK: - Body

    static let bodyLarge = BMTypography(
        size: 17, weight: .regular, lineHeight: 22, tracking: -0.41, design: .default
    )
    static let bodyMedium = BMTypography(
        size: 15, weight: .regular, lineHeight: 20, tracking: -0.24, design: .default
    )
    static let bodySmall = BMTypography(
        size: 13, weight: .regular, lineHeight: 18, tracking: -0.08, design: .default
    )

    // MARK: - Label

    static let labelLarge = BMTypography(
        size: 15, weight: .medium, lineHeight: 20, tracking: -0.24, design: .default
    )
    static let labelMedium = BMTypography(
        size: 13, weight: .medium, lineHeight: 18, tracking: -0.08, design: .default
    )
    static let labelSmall = BMTypography(
        size: 11, weight: .medium, lineHeight: 13, tracking: 0.06, design: .default
    )

    // MARK: - Caption

    static let caption = BMTypography(
        size: 12, weight: .regular, lineHeight: 16, tracking: 0, design: .default
    )
}
