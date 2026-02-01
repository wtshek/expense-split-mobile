import SwiftUI

extension AddExpenseView {
    var splitDetailsSection: some View {
        VStack(spacing: 0) {
            if viewModel.showSplitDetails {
                Divider().padding(.leading, SpacingTokens.section)

                VStack(spacing: SpacingTokens.lg) {
                    splitMethodPicker

                    switch viewModel.splitMethod {
                    case .equal:
                        equalSplitInfo
                    case .percentage:
                        percentageSplitFields
                    case .exact:
                        exactSplitFields
                    }
                }
                .padding(.horizontal, SpacingTokens.lg)
                .padding(.vertical, SpacingTokens.md)
                .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
        .clipped()
    }

    var splitMethodPicker: some View {
        Picker("", selection: $viewModel.splitMethod) {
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

    var percentageSplitFields: some View {
        VStack(spacing: SpacingTokens.sm) {
            ForEach(memberEntries, id: \.id) { entry in
                HStack(spacing: SpacingTokens.md) {
                    Text(entry.displayName)
                        .font(TypographyTokens.bodyLarge.font)
                        .tracking(TypographyTokens.bodyLarge.tracking)
                        .foregroundColor(ColorTokens.textPrimary)
                        .frame(width: 120, alignment: .leading)

                    TextField("0", text: percentageBinding(for: entry.id))
                        .font(TypographyTokens.bodyLarge.font)
                        .tracking(TypographyTokens.bodyLarge.tracking)
                        .foregroundColor(ColorTokens.textPrimary)
                        #if os(iOS)
                        .keyboardType(.decimalPad)
                        #endif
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

    var exactSplitFields: some View {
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

                        TextField("0.00", text: exactBinding(for: entry.id))
                            .font(TypographyTokens.bodyLarge.font)
                            .tracking(TypographyTokens.bodyLarge.tracking)
                            .foregroundColor(ColorTokens.textPrimary)
                            #if os(iOS)
                            .keyboardType(.decimalPad)
                            #endif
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

    func percentageBinding(for memberId: String) -> Binding<String> {
        Binding(
            get: { viewModel.percentageSplits[memberId] ?? "" },
            set: { viewModel.percentageSplits[memberId] = $0 }
        )
    }

    func exactBinding(for memberId: String) -> Binding<String> {
        Binding(
            get: { viewModel.exactSplits[memberId] ?? "" },
            set: { viewModel.exactSplits[memberId] = $0 }
        )
    }
}
