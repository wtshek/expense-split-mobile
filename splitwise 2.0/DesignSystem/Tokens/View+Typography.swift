import SwiftUI

extension View {
    func bmTypography(_ style: BMTypography) -> some View {
        self
            .font(style.font)
            .tracking(style.tracking)
            .lineSpacing(style.lineHeight - style.size)
    }
}
