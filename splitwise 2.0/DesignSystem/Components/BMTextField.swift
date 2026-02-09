import SwiftUI

enum BMTextFieldConfig {
    static let borderRadius: CGFloat = BorderRadiusTokens.md
    static let paddingVertical: CGFloat = SpacingTokens.md
    static let paddingHorizontal: CGFloat = SpacingTokens.lg
    static let borderWidth: CGFloat = 1
    static let textColor: Color = ColorTokens.textPrimary
}

struct BMTextField: View {
    let placeholder: String
    @Binding var text: String
    @FocusState private var isFocused: Bool

    init(_ placeholder: String, text: Binding<String>) {
        self.placeholder = placeholder
        self._text = text
    }

    var body: some View {
        TextField(placeholder, text: $text)
            .font(TypographyTokens.bodyLarge.font)
            .tracking(TypographyTokens.bodyLarge.tracking)
            .foregroundColor(BMTextFieldConfig.textColor)
            .padding(.vertical, BMTextFieldConfig.paddingVertical)
            .padding(.horizontal, BMTextFieldConfig.paddingHorizontal)
            .background(ColorTokens.backgroundSecondary)
            .cornerRadius(BMTextFieldConfig.borderRadius)
            .overlay(
                RoundedRectangle(cornerRadius: BMTextFieldConfig.borderRadius)
                    .stroke(
                        isFocused ? ColorTokens.primaryMain : ColorTokens.gray200,
                        lineWidth: BMTextFieldConfig.borderWidth
                    )
            )
            .focused($isFocused)
    }
}

#Preview {
    @Previewable @State var text = ""
    VStack(spacing: 16) {
        BMTextField("Enter your name", text: $text)
        BMTextField("Email address", text: .constant("john@example.com"))
    }
    .padding()
}
