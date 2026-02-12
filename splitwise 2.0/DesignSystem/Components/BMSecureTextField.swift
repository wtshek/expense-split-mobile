import SwiftUI

enum BMSecureTextFieldConfig {
    static let borderRadius: CGFloat = BorderRadiusTokens.md
    static let paddingVertical: CGFloat = SpacingTokens.md
    static let paddingHorizontal: CGFloat = SpacingTokens.lg
    static let borderWidth: CGFloat = 1
    static let iconSize: CGFloat = IconTokens.md
    static let errorSpacing: CGFloat = SpacingTokens.xs
}

struct BMSecureTextField: View {
    let placeholder: String
    @Binding var text: String
    let errorMessage: String?
    let onFocusChange: ((Bool) -> Void)?
    let accessibilityId: String?
    @State private var isSecure: Bool = true
    @FocusState private var isFocused: Bool

    private var isUITesting: Bool {
        CommandLine.arguments.contains("--ui-testing")
    }

    init(
        _ placeholder: String,
        text: Binding<String>,
        errorMessage: String? = nil,
        onFocusChange: ((Bool) -> Void)? = nil,
        accessibilityId: String? = nil
    ) {
        self.placeholder = placeholder
        self._text = text
        self.errorMessage = errorMessage
        self.onFocusChange = onFocusChange
        self.accessibilityId = accessibilityId
    }

    private var hasError: Bool {
        errorMessage != nil
    }

    private var borderColor: Color {
        if hasError {
            return ColorTokens.error
        }
        return isFocused ? ColorTokens.primaryMain : ColorTokens.gray200
    }

    var body: some View {
        VStack(alignment: .leading, spacing: BMSecureTextFieldConfig.errorSpacing) {
            Group {
                if isUITesting {
                    TextField(placeholder, text: $text)
                        .accessibilityIdentifier(accessibilityId ?? placeholder)
                        .textContentType(.oneTimeCode)
                        .autocorrectionDisabled()
                } else if isSecure {
                    SecureField(placeholder, text: $text)
                        .accessibilityIdentifier(accessibilityId ?? placeholder)
                } else {
                    TextField(placeholder, text: $text)
                        .accessibilityIdentifier(accessibilityId ?? placeholder)
                }
            }
            .font(TypographyTokens.bodyLarge.font)
            .tracking(TypographyTokens.bodyLarge.tracking)
            .focused($isFocused)
            .padding(.vertical, BMSecureTextFieldConfig.paddingVertical)
            .padding(.horizontal, BMSecureTextFieldConfig.paddingHorizontal)
            .padding(.trailing, 44)
            .foregroundColor(BMTextFieldConfig.textColor)
            .background(ColorTokens.backgroundSecondary)
            .cornerRadius(BMSecureTextFieldConfig.borderRadius)
            .overlay(
                RoundedRectangle(cornerRadius: BMSecureTextFieldConfig.borderRadius)
                    .stroke(
                        borderColor,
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
            .onChange(of: isFocused) { _, newValue in
                onFocusChange?(newValue)
            }

            if let error = errorMessage {
                Text(error)
                    .font(TypographyTokens.caption.font)
                    .tracking(TypographyTokens.caption.tracking)
                    .foregroundColor(ColorTokens.error)
            }
        }
    }
}

#Preview {
    @Previewable @State var password = ""
    VStack(spacing: 16) {
        BMSecureTextField("Password", text: $password)
        BMSecureTextField("Password", text: .constant("secret"), errorMessage: "Password must be at least 8 characters")
    }
    .padding()
}
