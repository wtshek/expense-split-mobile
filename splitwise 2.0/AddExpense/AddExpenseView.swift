import SwiftUI

struct AddExpenseView: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var authViewModel: AuthViewModel
    @StateObject var viewModel: AddExpenseViewModel

    init(authViewModel: AuthViewModel) {
        self.authViewModel = authViewModel
        let userId = authViewModel.currentUser?.idString ?? ""
        _viewModel = StateObject(wrappedValue: AddExpenseViewModel(currentUserId: userId))
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                ScrollView {
                    VStack(spacing: 0) {
                        groupRow
                        Divider().padding(.leading, SpacingTokens.section)
                        dateRow

                        ForEach(Array(viewModel.expenseItems.enumerated()), id: \.element.id) { index, item in
                            Divider().padding(.leading, SpacingTokens.section)
                            expenseItemSection(for: item, index: index)
                        }

                        Divider().padding(.leading, SpacingTokens.section)
                        addMoreButton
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
                await viewModel.fetchCategories()
            }
            .onChange(of: viewModel.didSave) { _, didSave in
                if didSave {
                    dismiss()
                }
            }
        }
    }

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
    AddExpenseView(authViewModel: AuthViewModel())
}
