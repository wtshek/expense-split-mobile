import SwiftUI

// MARK: - Category Picker Sheet

extension AddExpenseView {
    var categoryPickerSheet: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 0) {
                    ForEach(ExpenseCategory.allCases) { category in
                        Button {
                            viewModel.selectedCategory = category
                            viewModel.showCategoryPicker = false
                        } label: {
                            HStack(spacing: SpacingTokens.md) {
                                ZStack {
                                    Circle()
                                        .fill(ColorTokens.gray200)
                                        .frame(width: 36, height: 36)
                                    Image(systemName: category.iconName)
                                        .font(.system(size: 16))
                                        .foregroundColor(ColorTokens.textSecondary)
                                }

                                Text(category.displayName)
                                    .font(TypographyTokens.bodyLarge.font)
                                    .tracking(TypographyTokens.bodyLarge.tracking)
                                    .foregroundColor(ColorTokens.textPrimary)

                                Spacer()

                                if viewModel.selectedCategory == category {
                                    Image(systemName: "checkmark")
                                        .font(.system(size: 14, weight: .semibold))
                                        .foregroundColor(ColorTokens.textPrimary)
                                }
                            }
                            .padding(.horizontal, SpacingTokens.xl)
                            .padding(.vertical, SpacingTokens.md)
                        }
                        .buttonStyle(.plain)

                        if category != ExpenseCategory.allCases.last {
                            Divider().padding(.leading, SpacingTokens.section)
                        }
                    }
                }
            }
            .background(ColorTokens.backgroundPrimary)
            .navigationTitle("Category")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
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
