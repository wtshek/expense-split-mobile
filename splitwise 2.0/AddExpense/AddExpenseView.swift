import SwiftUI

struct AddExpenseView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject var viewModel = AddExpenseViewModel()

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                ScrollView {
                    VStack(spacing: SpacingTokens.xxl) {
                        amountSection
                        formSection
                    }
                    .padding(.top, SpacingTokens.lg)
                    .padding(.bottom, SpacingTokens.xxxl)
                }

                saveButton
            }
            .background(ColorTokens.backgroundPrimary)
            .navigationBarBackButtonHidden(true)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(ColorTokens.textPrimary)
                    }
                }
            }
            .sheet(isPresented: $viewModel.showCategoryPicker) {
                categoryPickerSheet
            }
            .sheet(isPresented: $viewModel.showGroupPicker) {
                groupPickerSheet
            }
            .alert("Error", isPresented: $viewModel.showError) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(viewModel.errorMessage ?? "An unexpected error occurred.")
            }
            .task {
                await viewModel.fetchGroups()
            }
            .onChange(of: viewModel.didSave) { _, didSave in
                if didSave {
                    dismiss()
                }
            }
        }
    }

    // MARK: - Amount Section

    private var amountSection: some View {
        VStack(spacing: SpacingTokens.lg) {
            HStack(alignment: .firstTextBaseline, spacing: SpacingTokens.xs) {
                Text("$")
                    .font(TypographyTokens.displayLarge.font)
                    .tracking(TypographyTokens.displayLarge.tracking)
                    .foregroundColor(viewModel.amount.isEmpty ? ColorTokens.textDisabled : ColorTokens.textPrimary)

                TextField("0.00", text: $viewModel.amount)
                    .font(TypographyTokens.displayLarge.font)
                    .tracking(TypographyTokens.displayLarge.tracking)
                    .foregroundColor(ColorTokens.textPrimary)
                    #if os(iOS)
                    .keyboardType(.decimalPad)
                    #endif
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, SpacingTokens.xl)

            TextField("Description", text: $viewModel.expenseName)
                .font(TypographyTokens.headlineLarge.font)
                .tracking(TypographyTokens.headlineLarge.tracking)
                .foregroundColor(ColorTokens.textPrimary)
                .padding(.horizontal, SpacingTokens.xl)
        }
    }

    // MARK: - Form Section

    private var formSection: some View {
        VStack(spacing: 0) {
            categoryRow
            Divider().padding(.leading, SpacingTokens.section)
            groupRow
            Divider().padding(.leading, SpacingTokens.section)
            splitRow
            if viewModel.isGroupExpense {
                splitDetailsSection
            }
            Divider().padding(.leading, SpacingTokens.section)
            dateRow
            Divider().padding(.leading, SpacingTokens.section)
            noteRow
        }
    }

    // MARK: - Category Row

    private var categoryRow: some View {
        Button {
            viewModel.showCategoryPicker = true
        } label: {
            HStack(spacing: SpacingTokens.md) {
                ZStack {
                    Circle()
                        .fill(ColorTokens.gray200)
                        .frame(width: 36, height: 36)
                    Image(systemName: viewModel.selectedCategory.iconName)
                        .font(.system(size: 16))
                        .foregroundColor(ColorTokens.textSecondary)
                }

                Text("Category")
                    .font(TypographyTokens.bodyLarge.font)
                    .tracking(TypographyTokens.bodyLarge.tracking)
                    .foregroundColor(ColorTokens.textSecondary)

                Spacer()

                Text(viewModel.categoryDisplayName)
                    .font(TypographyTokens.bodyLarge.font)
                    .tracking(TypographyTokens.bodyLarge.tracking)
                    .foregroundColor(ColorTokens.textPrimary)

                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(ColorTokens.textTertiary)
            }
            .padding(.horizontal, SpacingTokens.lg)
            .padding(.vertical, SpacingTokens.md)
        }
        .buttonStyle(.plain)
    }

    // MARK: - Group Row

    private var groupRow: some View {
        Button {
            viewModel.showGroupPicker = true
        } label: {
            HStack(spacing: SpacingTokens.md) {
                Image(systemName: "person.2.fill")
                    .font(.system(size: 16))
                    .foregroundColor(ColorTokens.textSecondary)
                    .frame(width: 36, height: 36)

                Text("Group")
                    .font(TypographyTokens.bodyLarge.font)
                    .tracking(TypographyTokens.bodyLarge.tracking)
                    .foregroundColor(ColorTokens.textSecondary)

                Spacer()

                Text(viewModel.groupDisplayName)
                    .font(TypographyTokens.bodyLarge.font)
                    .tracking(TypographyTokens.bodyLarge.tracking)
                    .foregroundColor(ColorTokens.textPrimary)

                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(ColorTokens.textTertiary)
            }
            .padding(.horizontal, SpacingTokens.lg)
            .padding(.vertical, SpacingTokens.md)
        }
        .buttonStyle(.plain)
    }

    // MARK: - Split Row

    private var splitRow: some View {
        Group {
            if viewModel.isGroupExpense {
                Button {
                    withAnimation(.easeInOut(duration: AnimationTokens.Duration.normal)) {
                        viewModel.showSplitDetails.toggle()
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

                        Text(viewModel.splitMethod.displayName)
                            .font(TypographyTokens.bodyLarge.font)
                            .tracking(TypographyTokens.bodyLarge.tracking)
                            .foregroundColor(ColorTokens.textPrimary)

                        Image(systemName: viewModel.showSplitDetails ? "chevron.up" : "chevron.down")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundColor(ColorTokens.textTertiary)
                    }
                    .padding(.horizontal, SpacingTokens.lg)
                    .padding(.vertical, SpacingTokens.md)
                }
                .buttonStyle(.plain)
            } else {
                HStack(spacing: SpacingTokens.md) {
                    Image(systemName: "person.fill")
                        .font(.system(size: 16))
                        .foregroundColor(ColorTokens.textSecondary)
                        .frame(width: 36, height: 36)

                    Text("Personal expense")
                        .font(TypographyTokens.bodyLarge.font)
                        .tracking(TypographyTokens.bodyLarge.tracking)
                        .foregroundColor(ColorTokens.textSecondary)

                    Spacer()
                }
                .padding(.horizontal, SpacingTokens.lg)
                .padding(.vertical, SpacingTokens.md)
            }
        }
    }

    // MARK: - Date Row

    private var dateRow: some View {
        HStack(spacing: SpacingTokens.md) {
            Image(systemName: "calendar")
                .font(.system(size: 16))
                .foregroundColor(ColorTokens.textSecondary)
                .frame(width: 36, height: 36)

            Text("Date")
                .font(TypographyTokens.bodyLarge.font)
                .tracking(TypographyTokens.bodyLarge.tracking)
                .foregroundColor(ColorTokens.textSecondary)

            Spacer()

            DatePicker(
                "",
                selection: $viewModel.date,
                displayedComponents: .date
            )
            .datePickerStyle(.compact)
            .labelsHidden()
        }
        .padding(.horizontal, SpacingTokens.lg)
        .padding(.vertical, SpacingTokens.sm)
    }

    // MARK: - Note Row

    private var noteRow: some View {
        HStack(spacing: SpacingTokens.md) {
            Image(systemName: "note.text")
                .font(.system(size: 16))
                .foregroundColor(ColorTokens.textSecondary)
                .frame(width: 36, height: 36)

            Text("Note")
                .font(TypographyTokens.bodyLarge.font)
                .tracking(TypographyTokens.bodyLarge.tracking)
                .foregroundColor(ColorTokens.textSecondary)

            TextField("Add a note", text: $viewModel.note)
                .font(TypographyTokens.bodyLarge.font)
                .tracking(TypographyTokens.bodyLarge.tracking)
                .foregroundColor(ColorTokens.textPrimary)
                .multilineTextAlignment(.trailing)
        }
        .padding(.horizontal, SpacingTokens.lg)
        .padding(.vertical, SpacingTokens.md)
    }

    // MARK: - Save Button

    private var saveButton: some View {
        Button {
            Task { await viewModel.saveExpense() }
        } label: {
            Group {
                if viewModel.isSaving {
                    ProgressView()
                        .tint(ColorTokens.primaryContrast)
                } else {
                    Text("Save Expense")
                        .font(TypographyTokens.labelLarge.font)
                        .tracking(TypographyTokens.labelLarge.tracking)
                }
            }
            .foregroundColor(viewModel.isValid ? ColorTokens.primaryContrast : ColorTokens.textDisabled)
            .frame(maxWidth: .infinity)
            .padding(.vertical, SpacingTokens.lg)
            .background(viewModel.isValid ? ColorTokens.primaryMain : ColorTokens.gray200)
            .clipShape(RoundedRectangle(cornerRadius: BorderRadiusTokens.xl))
        }
        .disabled(!viewModel.isValid || viewModel.isSaving)
        .padding(.horizontal, SpacingTokens.lg)
        .padding(.vertical, SpacingTokens.md)
        .background(ColorTokens.backgroundPrimary)
    }
}

#Preview {
    AddExpenseView()
}
