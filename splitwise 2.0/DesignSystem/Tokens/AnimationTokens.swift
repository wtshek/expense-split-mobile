import SwiftUI

enum AnimationTokens {

    enum Duration {
        static let instant: Double = 0.1
        static let fast: Double = 0.2
        static let normal: Double = 0.3
        static let slow: Double = 0.5
    }

    enum Easing {
        static let `default` = Animation.timingCurve(0.25, 0.1, 0.25, 1)
        static let easeIn = Animation.timingCurve(0.42, 0, 1, 1)
        static let easeOut = Animation.timingCurve(0, 0, 0.58, 1)
        static let easeInOut = Animation.timingCurve(0.42, 0, 0.58, 1)
        static let spring = Animation.timingCurve(0.175, 0.885, 0.32, 1.275)
    }
}
