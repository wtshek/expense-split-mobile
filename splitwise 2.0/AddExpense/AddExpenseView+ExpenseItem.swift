import SwiftUI

extension AddExpenseView {
    func expenseItemSection(for item: ExpenseItem, index: Int) -> some View {
        VStack(spacing: 0) {
            if viewModel.canRemoveItem {
                HStack {
                    Text("Item \(index + 1)")
                        .font(TypographyTokens.labelMedium.font)
                        .tracking(TypographyTokens.labelMedium.tracking)
                        .foregroundColor(ColorTokens.textTertiary)

                    Spacer()

                    Button {
                        viewModel.removeExpenseItem(id: item.id)
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 16))
                            .foregroundColor(ColorTokens.textTertiary)
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, SpacingTokens.lg)
                .padding(.top, SpacingTokens.sm)
                .padding(.bottom, SpacingTokens.xxs)
            }

            categoryRow(for: item)
            Divider().padding(.leading, SpacingTokens.section)
            amountRow(for: item)
            if viewModel.isGroupExpense {
                Divider().padding(.leading, SpacingTokens.section)
                splitRow(for: item)
                splitDetailsSection(for: item)
            }
            Divider().padding(.leading, SpacingTokens.section)
            noteRow(for: item)
        }
    }

    func categoryRow(for item: ExpenseItem) -> some View {
        Button {
            viewModel.categoryPickerTargetItemId = item.id
            viewModel.navigationPath.append(AddExpenseRoute.categoryPicker)
        } label: {
            HStack(spacing: SpacingTokens.md) {
                ZStack {
                    Circle()
                        .fill(item.selectedCategory?.color ?? ColorTokens.gray200)
                        .frame(width: 36, height: 36)
                    Image(systemName: item.selectedCategory?.iconName ?? "ellipsis.circle.fill")
                        .font(.system(size: 16))
                        .foregroundColor(item.selectedCategory != nil ? ColorTokens.white : ColorTokens.textSecondary)
                }

                Text("Category")
                    .font(TypographyTokens.bodyLarge.font)
                    .tracking(TypographyTokens.bodyLarge.tracking)
                    .foregroundColor(ColorTokens.textSecondary)

                Spacer()

                Text(item.selectedCategory?.displayName ?? "Select")
                    .font(TypographyTokens.bodyLarge.font)
                    .tracking(TypographyTokens.bodyLarge.tracking)
                    .foregroundColor(item.selectedCategory != nil ? ColorTokens.textPrimary : ColorTokens.textTertiary)

                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(ColorTokens.textTertiary)
            }
            .padding(.horizontal, SpacingTokens.lg)
            .padding(.vertical, SpacingTokens.md)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("addexpense_category_row_\(viewModel.expenseItems.firstIndex(where: { $0.id == item.id }) ?? 0)")
    }

    func amountRow(for item: ExpenseItem) -> some View {
        HStack(spacing: SpacingTokens.md) {
            Text("$")
                .font(TypographyTokens.bodyLarge.font)
                .foregroundColor(ColorTokens.textSecondary)
                .frame(width: 36, height: 36)

            Text("Amount")
                .font(TypographyTokens.bodyLarge.font)
                .tracking(TypographyTokens.bodyLarge.tracking)
                .foregroundColor(ColorTokens.textSecondary)

            TextField("0.00", text: itemBinding(for: item.id, keyPath: \.amount))
                .font(TypographyTokens.bodyLarge.font)
                .tracking(TypographyTokens.bodyLarge.tracking)
                .foregroundColor(ColorTokens.textPrimary)
                .keyboardType(.decimalPad)
                .multilineTextAlignment(.trailing)
                .accessibilityIdentifier("addexpense_amount_field_\(viewModel.expenseItems.firstIndex(where: { $0.id == item.id }) ?? 0)")
        }
        .padding(.horizontal, SpacingTokens.lg)
        .padding(.vertical, SpacingTokens.md)
    }

    func noteRow(for item: ExpenseItem) -> some View {
        HStack(spacing: SpacingTokens.md) {
            Image(systemName: "note.text")
                .font(.system(size: 16))
                .foregroundColor(ColorTokens.textSecondary)
                .frame(width: 36, height: 36)

            Text("Note")
                .font(TypographyTokens.bodyLarge.font)
                .tracking(TypographyTokens.bodyLarge.tracking)
                .foregroundColor(ColorTokens.textSecondary)

            TextField("Add a note", text: itemBinding(for: item.id, keyPath: \.note))
                .font(TypographyTokens.bodyLarge.font)
                .tracking(TypographyTokens.bodyLarge.tracking)
                .foregroundColor(ColorTokens.textPrimary)
                .multilineTextAlignment(.trailing)
                .accessibilityIdentifier("addexpense_note_field_\(viewModel.expenseItems.firstIndex(where: { $0.id == item.id }) ?? 0)")
        }
        .padding(.horizontal, SpacingTokens.lg)
        .padding(.vertical, SpacingTokens.md)
    }

    func splitRow(for item: ExpenseItem) -> some View {
        Button {
            withAnimation(.easeInOut(duration: AnimationTokens.Duration.normal)) {
                if let index = viewModel.expenseItems.firstIndex(where: { $0.id == item.id }) {
                    viewModel.expenseItems[index].showSplitDetails.toggle()
                }
            }
        } label: {
            HStack(spacing: SpacingTokens.md) {
                Image(systemName: "divide")
                    .font(.system(size: 16))
                    .foregroundColor(ColorTokens.textSecondary)
                    .frame(width: 36, height: 36)

                Text("Split")
                    .font(TypographyTokens.bodyLarge.font)
                    .tracking(TypographyTokens.bodyLarge.tracking)
                    .foregroundColor(ColorTokens.textSecondary)

                Spacer()

                Text(item.splitMethod.displayName)
                    .font(TypographyTokens.bodyLarge.font)
                    .tracking(TypographyTokens.bodyLarge.tracking)
                    .foregroundColor(ColorTokens.textPrimary)

                Image(systemName: item.showSplitDetails ? "chevron.up" : "chevron.down")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(ColorTokens.textTertiary)
            }
            .padding(.horizontal, SpacingTokens.lg)
            .padding(.vertical, SpacingTokens.md)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("addexpense_split_row_\(viewModel.expenseItems.firstIndex(where: { $0.id == item.id }) ?? 0)")
    }

    func itemBinding(for id: UUID, keyPath: WritableKeyPath<ExpenseItem, String>) -> Binding<String> {
        Binding(
            get: {
                viewModel.expenseItems.first { $0.id == id }?[keyPath: keyPath] ?? ""
            },
            set: { newValue in
                if let index = viewModel.expenseItems.firstIndex(where: { $0.id == id }) {
                    viewModel.expenseItems[index][keyPath: keyPath] = newValue
                }
            }
        )
    }
}
