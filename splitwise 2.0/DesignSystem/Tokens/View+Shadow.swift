import SwiftUI

extension View {
    func bmShadow(_ shadow: BMShadow) -> some View {
        self.shadow(
            color: shadow.color.opacity(shadow.opacity),
            radius: shadow.blur / 2,
            x: shadow.x,
            y: shadow.y
        )
    }
}
