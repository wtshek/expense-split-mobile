import SwiftUI

struct CategoryEditModal: View {
    let isEditing: Bool
    @Binding var name: String
    @Binding var color: Color
    let canSave: Bool
    let onSave: () -> Void
    let onCancel: () -> Void

    var body: some View {
        VStack(spacing: SpacingTokens.xl) {
            HStack(spacing: SpacingTokens.md) {
                ColorPicker("", selection: $color, supportsOpacity: false)
                    .labelsHidden()
                    .frame(width: 44, height: 44)

                BMTextField("Enter category name", text: $name)
            }

            HStack(spacing: SpacingTokens.md) {
                BMButton("Cancel", style: .secondary) {
                    onCancel()
                }

                BMButton("Save", style: .primary) {
                    onSave()
                }
                .opacity(canSave ? 1.0 : 0.5)
                .disabled(!canSave)
            }
        }
        .padding(.horizontal, SpacingTokens.lg)
        .background(ColorTokens.backgroundPrimary)
    }
}

#Preview("Add Category") {
    CategoryEditModal(
        isEditing: false,
        name: .constant(""),
        color: .constant(Color(hex: "4ECDC4")),
        canSave: false,
        onSave: {},
        onCancel: {}
    )
}

#Preview("Edit Category") {
    CategoryEditModal(
        isEditing: true,
        name: .constant("Food & Dining"),
        color: .constant(Color(hex: "FF6B6B")),
        canSave: true,
        onSave: {},
        onCancel: {}
    )
}
