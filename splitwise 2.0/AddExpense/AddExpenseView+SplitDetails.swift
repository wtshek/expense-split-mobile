import SwiftUI

extension AddExpenseView {
    func splitDetailsSection(for item: ExpenseItem) -> some View {
        VStack(spacing: 0) {
            if item.showSplitDetails {
                Divider().padding(.leading, SpacingTokens.section)

                VStack(spacing: SpacingTokens.lg) {
                    splitMethodPicker(for: item)

                    switch item.splitMethod {
                    case .equal:
                        equalSplitInfo
                    case .percentage:
                        percentageSplitFields(for: item)
                    case .exact:
                        exactSplitFields(for: item)
                    }
                }
                .padding(.horizontal, SpacingTokens.lg)
                .padding(.vertical, SpacingTokens.md)
                .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
        .clipped()
    }

    func splitMethodPicker(for item: ExpenseItem) -> some View {
        Picker("", selection: splitMethodBinding(for: item.id)) {
            ForEach(SplitMethod.allCases) { method in
                Text(method.displayName).tag(method)
            }
        }
        .pickerStyle(.segmented)
    }

    var equalSplitInfo: some View {
        HStack(spacing: SpacingTokens.sm) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 16))
                .foregroundColor(ColorTokens.textSecondary)

            Text("Split equally among \(viewModel.groupMembers.count) people")
                .font(TypographyTokens.bodyMedium.font)
                .tracking(TypographyTokens.bodyMedium.tracking)
                .foregroundColor(ColorTokens.textSecondary)

            Spacer()
        }
    }

    private var memberEntries: [(id: String, displayName: String)] {
        guard viewModel.selectedGroup != nil else { return [] }
        let currentId = UUID(uuidString: AddExpenseViewModel.currentUserId)
        return viewModel.members
            .filter { $0.user_id != currentId }
            .map { (id: $0.user_id.uuidString, displayName: $0.profiles.display_name ?? $0.user_id.uuidString) }
    }

    func percentageSplitFields(for item: ExpenseItem) -> some View {
        VStack(spacing: SpacingTokens.sm) {
            ForEach(memberEntries, id: \.id) { entry in
                HStack(spacing: SpacingTokens.md) {
                    Text(entry.displayName)
                        .font(TypographyTokens.bodyLarge.font)
                        .tracking(TypographyTokens.bodyLarge.tracking)
                        .foregroundColor(ColorTokens.textPrimary)
                        .frame(width: 120, alignment: .leading)

                    TextField("0", text: percentageBinding(for: entry.id, itemId: item.id))
                        .font(TypographyTokens.bodyLarge.font)
                        .tracking(TypographyTokens.bodyLarge.tracking)
                        .foregroundColor(ColorTokens.textPrimary)
                        .keyboardType(.decimalPad)
                        .multilineTextAlignment(.trailing)
                        .padding(.horizontal, SpacingTokens.md)
                        .padding(.vertical, SpacingTokens.sm)
                        .background(ColorTokens.backgroundPrimary)
                        .clipShape(RoundedRectangle(cornerRadius: BorderRadiusTokens.sm))

                    Text("%")
                        .font(TypographyTokens.bodyLarge.font)
                        .foregroundColor(ColorTokens.textSecondary)
                }
            }
        }
    }

    func exactSplitFields(for item: ExpenseItem) -> some View {
        VStack(spacing: SpacingTokens.sm) {
            ForEach(memberEntries, id: \.id) { entry in
                HStack(spacing: SpacingTokens.md) {
                    Text(entry.displayName)
                        .font(TypographyTokens.bodyLarge.font)
                        .tracking(TypographyTokens.bodyLarge.tracking)
                        .foregroundColor(ColorTokens.textPrimary)
                        .frame(width: 120, alignment: .leading)

                    HStack(spacing: SpacingTokens.xxs) {
                        Text("$")
                            .font(TypographyTokens.bodyLarge.font)
                            .foregroundColor(ColorTokens.textSecondary)

                        TextField("0.00", text: exactBinding(for: entry.id, itemId: item.id))
                            .font(TypographyTokens.bodyLarge.font)
                            .tracking(TypographyTokens.bodyLarge.tracking)
                            .foregroundColor(ColorTokens.textPrimary)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                    }
                    .padding(.horizontal, SpacingTokens.md)
                    .padding(.vertical, SpacingTokens.sm)
                    .background(ColorTokens.backgroundPrimary)
                    .clipShape(RoundedRectangle(cornerRadius: BorderRadiusTokens.sm))
                }
            }
        }
    }

    func splitMethodBinding(for itemId: UUID) -> Binding<SplitMethod> {
        Binding(
            get: {
                viewModel.expenseItems.first { $0.id == itemId }?.splitMethod ?? .equal
            },
            set: { newValue in
                if let index = viewModel.expenseItems.firstIndex(where: { $0.id == itemId }) {
                    viewModel.expenseItems[index].splitMethod = newValue
                }
            }
        )
    }

    func percentageBinding(for memberId: String, itemId: UUID) -> Binding<String> {
        Binding(
            get: {
                viewModel.expenseItems.first { $0.id == itemId }?.percentageSplits[memberId] ?? ""
            },
            set: { newValue in
                if let index = viewModel.expenseItems.firstIndex(where: { $0.id == itemId }) {
                    viewModel.expenseItems[index].percentageSplits[memberId] = newValue
                }
            }
        )
    }

    func exactBinding(for memberId: String, itemId: UUID) -> Binding<String> {
        Binding(
            get: {
                viewModel.expenseItems.first { $0.id == itemId }?.exactSplits[memberId] ?? ""
            },
            set: { newValue in
                if let index = viewModel.expenseItems.firstIndex(where: { $0.id == itemId }) {
                    viewModel.expenseItems[index].exactSplits[memberId] = newValue
                }
            }
        )
    }
}
