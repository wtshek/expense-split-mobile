import SwiftUI

enum BMSecureTextFieldConfig {
    static let borderRadius: CGFloat = BorderRadiusTokens.md
    static let paddingVertical: CGFloat = SpacingTokens.md
    static let paddingHorizontal: CGFloat = SpacingTokens.lg
    static let borderWidth: CGFloat = 1
    static let iconSize: CGFloat = IconTokens.md
}

struct BMSecureTextField: View {
    let placeholder: String
    @Binding var text: String
    @State private var isSecure: Bool = true
    @FocusState private var isFocused: Bool

    init(_ placeholder: String, text: Binding<String>) {
        self.placeholder = placeholder
        self._text = text
    }

    var body: some View {
        Group {
            if isSecure {
                SecureField(placeholder, text: $text)
            } else {
                TextField(placeholder, text: $text)
            }
        }
        .font(TypographyTokens.bodyLarge.font)
        .tracking(TypographyTokens.bodyLarge.tracking)
        .focused($isFocused)
        .padding(.vertical, BMSecureTextFieldConfig.paddingVertical)
        .padding(.horizontal, BMSecureTextFieldConfig.paddingHorizontal)
        .padding(.trailing, 44)
        .background(ColorTokens.backgroundSecondary)
        .cornerRadius(BMSecureTextFieldConfig.borderRadius)
        .overlay(
            RoundedRectangle(cornerRadius: BMSecureTextFieldConfig.borderRadius)
                .stroke(
                    isFocused ? ColorTokens.primaryMain : ColorTokens.gray200,
                    lineWidth: BMSecureTextFieldConfig.borderWidth
                )
        )
        .overlay(alignment: .trailing) {
            Button {
                isSecure.toggle()
            } label: {
                Image(systemName: isSecure ? "eye.slash" : "eye")
                    .foregroundColor(ColorTokens.gray400)
                    .frame(width: BMSecureTextFieldConfig.iconSize, height: BMSecureTextFieldConfig.iconSize)
            }
            .frame(width: 44, height: 44)
            .contentShape(Rectangle())
        }
    }
}
