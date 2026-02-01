import SwiftUI

extension AddExpenseView {
    var groupPickerSheet: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 0) {
                    Button {
                        viewModel.selectedGroup = nil
                        viewModel.members = []
                        viewModel.showSplitDetails = false
                        viewModel.initializeSplits()
                        viewModel.showGroupPicker = false
                    } label: {
                        HStack(spacing: SpacingTokens.md) {
                            Image(systemName: "person.fill")
                                .font(.system(size: 16))
                                .foregroundColor(ColorTokens.textSecondary)
                                .frame(width: 36, height: 36)

                            Text("No group (personal)")
                                .font(TypographyTokens.bodyLarge.font)
                                .tracking(TypographyTokens.bodyLarge.tracking)
                                .foregroundColor(ColorTokens.textPrimary)

                            Spacer()

                            if viewModel.selectedGroup == nil {
                                Image(systemName: "checkmark")
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundColor(ColorTokens.textPrimary)
                            }
                        }
                        .padding(.horizontal, SpacingTokens.xl)
                        .padding(.vertical, SpacingTokens.md)
                    }
                    .buttonStyle(.plain)

                    Divider().padding(.leading, SpacingTokens.section)

                    if viewModel.isLoadingGroups {
                        ProgressView()
                            .padding(.vertical, SpacingTokens.xxl)
                    } else {
                        ForEach(viewModel.groups) { group in
                            Button {
                                viewModel.selectedGroup = group
                                viewModel.initializeSplits()
                                viewModel.showGroupPicker = false
                                Task {
                                    await viewModel.fetchMembers(for: group.id.uuidString)
                                    viewModel.initializeSplits()
                                }
                            } label: {
                                HStack(spacing: SpacingTokens.md) {
                                    Image(systemName: "person.2.fill")
                                        .font(.system(size: 16))
                                        .foregroundColor(ColorTokens.textSecondary)
                                        .frame(width: 36, height: 36)

                                    VStack(alignment: .leading, spacing: SpacingTokens.xxs) {
                                        Text(group.name)
                                            .font(TypographyTokens.bodyLarge.font)
                                            .tracking(TypographyTokens.bodyLarge.tracking)
                                            .foregroundColor(ColorTokens.textPrimary)

                                        if let desc = group.description, !desc.isEmpty {
                                            Text(desc)
                                                .font(TypographyTokens.bodySmall.font)
                                                .tracking(TypographyTokens.bodySmall.tracking)
                                                .foregroundColor(ColorTokens.textTertiary)
                                                .lineLimit(1)
                                        }
                                    }

                                    Spacer()

                                    if viewModel.selectedGroup?.id == group.id {
                                        Image(systemName: "checkmark")
                                            .font(.system(size: 14, weight: .semibold))
                                            .foregroundColor(ColorTokens.textPrimary)
                                    }
                                }
                                .padding(.horizontal, SpacingTokens.xl)
                                .padding(.vertical, SpacingTokens.md)
                            }
                            .buttonStyle(.plain)

                            if group.id != viewModel.groups.last?.id {
                                Divider().padding(.leading, SpacingTokens.section)
                            }
                        }
                    }
                }
            }
            .background(ColorTokens.backgroundPrimary)
            .navigationTitle("Group")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Done") {
                        viewModel.showGroupPicker = false
                    }
                    .foregroundColor(ColorTokens.textPrimary)
                }
            }
        }
        .presentationBackground(ColorTokens.backgroundPrimary)
        .presentationDetents([.medium, .large])
    }
}
