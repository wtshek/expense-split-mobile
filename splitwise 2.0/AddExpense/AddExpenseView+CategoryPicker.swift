import SwiftUI

extension AddExpenseView {
    private var targetItemCategory: Category? {
        guard let targetId = viewModel.categoryPickerTargetItemId,
              let item = viewModel.expenseItems.first(where: { $0.id == targetId }) else {
            return nil
        }
        return item.selectedCategory
    }

    var categoryPickerSheet: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 0) {
                    ForEach(viewModel.categories) { category in
                        Button {
                            if let targetId = viewModel.categoryPickerTargetItemId,
                               let index = viewModel.expenseItems.firstIndex(where: { $0.id == targetId }) {
                                viewModel.expenseItems[index].selectedCategory = category
                            }
                            viewModel.showCategoryPicker = false
                        } label: {
                            HStack(spacing: SpacingTokens.md) {
                                ZStack {
                                    Circle()
                                        .fill(category.color)
                                        .frame(width: 36, height: 36)
                                    Image(systemName: category.iconName)
                                        .font(.system(size: 16))
                                        .foregroundColor(ColorTokens.white)
                                }

                                Text(category.displayName)
                                    .font(TypographyTokens.bodyLarge.font)
                                    .tracking(TypographyTokens.bodyLarge.tracking)
                                    .foregroundColor(ColorTokens.textPrimary)

                                Spacer()

                                if targetItemCategory?.id == category.id {
                                    Image(systemName: "checkmark")
                                        .font(.system(size: 14, weight: .semibold))
                                        .foregroundColor(ColorTokens.textPrimary)
                                }
                            }
                            .padding(.horizontal, SpacingTokens.xl)
                            .padding(.vertical, SpacingTokens.md)
                        }
                        .buttonStyle(.plain)

                        if category.id != viewModel.categories.last?.id {
                            Divider().padding(.leading, SpacingTokens.section)
                        }
                    }
                }
            }
            .background(ColorTokens.backgroundPrimary)
            .navigationTitle("Category")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Done") {
                        viewModel.showCategoryPicker = false
                    }
                    .foregroundColor(ColorTokens.textPrimary)
                }
            }
        }
        .presentationBackground(ColorTokens.backgroundPrimary)
        .presentationDetents([.medium, .large])
    }
}
