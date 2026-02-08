import SwiftUI

struct CategoryEditModal: View {
    let isEditing: Bool
    @Binding var name: String
    @Binding var color: Color
    @Binding var iconName: String
    let canSave: Bool
    let onSave: () -> Void
    let onCancel: () -> Void

    private let iconOptions = [
        "fork.knife", "car.fill", "bag.fill", "film.fill",
        "bolt.fill", "heart.fill", "airplane", "ellipsis.circle.fill",
        "house.fill", "star.fill", "gift.fill", "book.fill",
        "music.note", "gamecontroller.fill", "pawprint.fill",
        "cup.and.saucer.fill", "dumbbell.fill", "briefcase.fill"
    ]

    private let iconColumns = Array(repeating: GridItem(.flexible()), count: 6)

    var body: some View {
        VStack(spacing: SpacingTokens.xl) {
            HStack(spacing: SpacingTokens.md) {
                ColorPicker("", selection: $color, supportsOpacity: false)
                    .labelsHidden()
                    .frame(width: 44, height: 44)

                BMTextField("Enter category name", text: $name)
            }

            LazyVGrid(columns: iconColumns, spacing: SpacingTokens.sm) {
                ForEach(iconOptions, id: \.self) { icon in
                    Button {
                        iconName = icon
                    } label: {
                        ZStack {
                            Circle()
                                .fill(iconName == icon ? color : ColorTokens.gray200)
                                .frame(width: 40, height: 40)
                            Image(systemName: icon)
                                .font(.system(size: 16))
                                .foregroundColor(iconName == icon ? ColorTokens.white : ColorTokens.textSecondary)
                        }
                    }
                    .buttonStyle(.plain)
                }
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
        iconName: .constant("fork.knife"),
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
        iconName: .constant("fork.knife"),
        canSave: true,
        onSave: {},
        onCancel: {}
    )
}
