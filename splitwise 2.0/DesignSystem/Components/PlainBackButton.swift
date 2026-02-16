import SwiftUI

struct PlainBackButtonConfig {
    let iconName: String
    let iconSize: CGFloat
    let iconWeight: Font.Weight
    let foregroundColor: Color
    let accessibilityId: String

    static let `default` = PlainBackButtonConfig()

    init(accessibilityId: String = "back_button") {
        self.iconName = "chevron.left"
        self.iconSize = 18
        self.iconWeight = .semibold
        self.foregroundColor = ColorTokens.textPrimary
        self.accessibilityId = accessibilityId
    }
}

struct PlainBackButtonModifier: ViewModifier {
    @Environment(\.dismiss) private var dismiss
    let accessibilityId: String
    let customAction: (() -> Void)?

    func body(content: Content) -> some View {
        content
            .navigationBarBackButtonHidden(true)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button {
                        if let customAction {
                            customAction()
                        } else {
                            dismiss()
                        }
                    } label: {
                        Image(systemName: PlainBackButtonConfig.default.iconName)
                            .font(.system(
                                size: PlainBackButtonConfig.default.iconSize,
                                weight: PlainBackButtonConfig.default.iconWeight
                            ))
                            .foregroundColor(PlainBackButtonConfig.default.foregroundColor)
                    }
                    .accessibilityIdentifier(accessibilityId)
                }
            }
    }
}

extension View {
    func plainBackButton(
        accessibilityId: String = "back_button",
        action: (() -> Void)? = nil
    ) -> some View {
        modifier(PlainBackButtonModifier(
            accessibilityId: accessibilityId,
            customAction: action
        ))
    }
}
