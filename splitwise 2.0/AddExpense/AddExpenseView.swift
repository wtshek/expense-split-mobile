import SwiftUI

struct AddExpenseView: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var authViewModel: AuthViewModel
    @StateObject var viewModel: AddExpenseViewModel

    init(authViewModel: AuthViewModel, editingExpense: Expense? = nil) {
        self.authViewModel = authViewModel
        let userId = authViewModel.currentUser?.idString ?? ""
        _viewModel = StateObject(wrappedValue: AddExpenseViewModel(currentUserId: userId, editingExpense: editingExpense))
    }

    var body: some View {
        NavigationStack(path: $viewModel.navigationPath) {
            VStack(spacing: 0) {
                ScrollView {
                    VStack(spacing: 0) {
                        if viewModel.hasSettledSplits {
                            HStack {
                                Image(systemName: "exclamationmark.triangle.fill")
                                    .foregroundColor(.orange)
                                Text("This expense has settled splits. Editing or deleting may affect settlement records.")
                                    .bmTypography(TypographyTokens.bodySmall)
                                    .foregroundColor(.orange)
                            }
                            .padding(.horizontal, SpacingTokens.lg)
                            .padding(.vertical, SpacingTokens.sm)
                        }

                        groupRow
                        Divider().padding(.leading, SpacingTokens.section)
                        dateRow

                        ForEach(Array(viewModel.expenseItems.enumerated()), id: \.element.id) { index, item in
                            Divider().padding(.leading, SpacingTokens.section)
                            expenseItemSection(for: item, index: index)
                        }

                        if !viewModel.isEditMode {
                            Divider().padding(.leading, SpacingTokens.section)
                            addMoreButton
                        }
                    }
                    .padding(.top, SpacingTokens.lg)
                    .padding(.bottom, SpacingTokens.xxxl)
                }
                .overlay {
                    if viewModel.isLoadingDetails {
                        ProgressView()
                    }
                }

                if viewModel.isEditMode {
                    Button {
                        viewModel.showDeleteConfirmation = true
                    } label: {
                        HStack {
                            if viewModel.isDeleting {
                                ProgressView().tint(.red)
                            } else {
                                Text("Delete Expense")
                                    .font(TypographyTokens.labelLarge.font)
                            }
                        }
                        .foregroundColor(.red)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, SpacingTokens.lg)
                    }
                    .disabled(viewModel.isDeleting)
                    .accessibilityIdentifier("addexpense_delete_button")
                    .padding(.horizontal, SpacingTokens.lg)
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
                    .accessibilityIdentifier("addexpense_back_button")
                }
            }
            .navigationDestination(for: AddExpenseRoute.self) { route in
                switch route {
                case .categoryPicker:
                    categoryPickerView
                case .groupPicker:
                    groupPickerView
                }
            }
            .alert("Error", isPresented: $viewModel.showError) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(viewModel.errorMessage ?? "An unexpected error occurred.")
            }
            .alert("Delete Expense", isPresented: $viewModel.showDeleteConfirmation) {
                Button("Delete", role: .destructive) {
                    Task { await viewModel.deleteExpense() }
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("Are you sure you want to delete this expense? This cannot be undone.")
            }
            .task {
                await viewModel.fetchGroups()
                await viewModel.fetchCategories()
                if viewModel.isEditMode {
                    await viewModel.loadExpenseDetails()
                }
            }
            .onChange(of: viewModel.didSave) { _, didSave in
                if didSave {
                    dismiss()
                }
            }
            .onChange(of: viewModel.didDelete) { _, didDelete in
                if didDelete {
                    dismiss()
                }
            }
        }
    }

    private var groupRow: some View {
        Button {
            viewModel.navigationPath.append(AddExpenseRoute.groupPicker)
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
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("addexpense_group_row")
    }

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
        .accessibilityIdentifier("addexpense_date_row")
    }

    private var addMoreButton: some View {
        Button {
            viewModel.addExpenseItem()
        } label: {
            HStack(spacing: SpacingTokens.md) {
                Image(systemName: "plus.circle.fill")
                    .font(.system(size: 16))
                    .foregroundColor(ColorTokens.primaryMain)
                    .frame(width: 36, height: 36)

                Text("Add another expense")
                    .font(TypographyTokens.bodyLarge.font)
                    .tracking(TypographyTokens.bodyLarge.tracking)
                    .foregroundColor(ColorTokens.primaryMain)

                Spacer()
            }
            .padding(.horizontal, SpacingTokens.lg)
            .padding(.vertical, SpacingTokens.md)
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("addexpense_add_more_button")
    }

    private var saveButton: some View {
        Button {
            Task { await viewModel.saveExpense() }
        } label: {
            Group {
                if viewModel.isSaving {
                    ProgressView()
                        .tint(ColorTokens.primaryContrast)
                } else {
                    Text(viewModel.isEditMode ? "Save Changes" : "Save Expense")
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
        .accessibilityIdentifier("addexpense_save_button")
        .padding(.horizontal, SpacingTokens.lg)
        .padding(.vertical, SpacingTokens.md)
        .background(ColorTokens.backgroundPrimary)
    }
}

#Preview {
    AddExpenseView(authViewModel: AuthViewModel())
}
