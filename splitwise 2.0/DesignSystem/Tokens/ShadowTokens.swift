import SwiftUI

struct BMShadow {
    let x: CGFloat
    let y: CGFloat
    let blur: CGFloat
    let opacity: Double
    let color: Color

    init(x: CGFloat, y: CGFloat, blur: CGFloat, opacity: Double, color: Color = .black) {
        self.x = x
        self.y = y
        self.blur = blur
        self.opacity = opacity
        self.color = color
    }
}

enum ShadowTokens {
    static let sm = BMShadow(x: 0, y: 1, blur: 2, opacity: 0.05)
    static let md = BMShadow(x: 0, y: 2, blur: 8, opacity: 0.08)
    static let lg = BMShadow(x: 0, y: 4, blur: 16, opacity: 0.12)
    static let xl = BMShadow(x: 0, y: 8, blur: 32, opacity: 0.16)
    static let card = BMShadow(x: 0, y: 2, blur: 12, opacity: 0.06)
    static let button = BMShadow(x: 0, y: 4, blur: 12, opacity: 0.3, color: ColorTokens.primaryMain)
}
