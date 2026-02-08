import SwiftUI

struct ManageCategoriesView: View {
    let currentUserId: String
    @StateObject private var viewModel: ManageCategoriesViewModel
    @Environment(\.dismiss) private var dismiss

    init(currentUserId: String) {
        self.currentUserId = currentUserId
        _viewModel = StateObject(wrappedValue: ManageCategoriesViewModel(currentUserId: currentUserId))
    }

    var body: some View {
        VStack(spacing: 0) {
            if viewModel.isLoading {
                ProgressView()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if viewModel.categories.isEmpty {
                emptyState
            } else {
                categoryList
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(ColorTokens.backgroundPrimary)
        .navigationTitle("Manage Categories")
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button(action: { dismiss() }) {
                    Image(systemName: "chevron.left")
                        .font(.system(size: IconTokens.md, weight: .medium))
                        .foregroundColor(ColorTokens.textPrimary)
                }
            }
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(action: { viewModel.startAdding() }) {
                    Image(systemName: "plus")
                        .font(.system(size: IconTokens.md, weight: .medium))
                        .foregroundColor(ColorTokens.primaryMain)
                }
            }
        }
        .task {
            await viewModel.fetchCategories()
        }
        .sheet(isPresented: $viewModel.showModal) {
            CategoryEditModal(
                isEditing: viewModel.isEditing,
                name: $viewModel.modalName,
                color: $viewModel.modalColor,
                iconName: $viewModel.modalIconName,
                canSave: viewModel.canSave,
                onSave: { Task { await viewModel.save() } },
                onCancel: { viewModel.cancelModal() }
            )
            .presentationDetents([.height(380)])
            .presentationBackground(ColorTokens.backgroundPrimary)
            .presentationDragIndicator(.visible)
        }
        .alert("Error", isPresented: $viewModel.showError) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(viewModel.errorMessage ?? "Something went wrong")
        }
    }

    private var emptyState: some View {
        VStack(spacing: SpacingTokens.sm) {
            Text("No categories yet")
                .font(TypographyTokens.bodyLarge.font)
                .tracking(TypographyTokens.bodyLarge.tracking)
                .foregroundColor(ColorTokens.textPrimary)

            Text("Tap + to add your first category")
                .font(TypographyTokens.bodyMedium.font)
                .tracking(TypographyTokens.bodyMedium.tracking)
                .foregroundColor(ColorTokens.textSecondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var categoryList: some View {
        ScrollView {
            LazyVStack(spacing: 0) {
                ForEach(viewModel.categories) { category in
                    categoryRow(category)

                    if category.id != viewModel.categories.last?.id {
                        Divider()
                            .background(ColorTokens.gray200)
                            .padding(.leading, SpacingTokens.lg)
                    }
                }
            }
        }
    }

    private func categoryRow(_ category: Category) -> some View {
        HStack(spacing: SpacingTokens.md) {
            ZStack {
                Circle()
                    .fill(category.color)
                    .frame(width: 28, height: 28)
                Image(systemName: category.iconName)
                    .font(.system(size: 12))
                    .foregroundColor(ColorTokens.white)
            }

            Text(category.displayName)
                .font(TypographyTokens.bodyLarge.font)
                .tracking(TypographyTokens.bodyLarge.tracking)
                .foregroundColor(ColorTokens.textPrimary)

            Spacer()

            Button(action: { viewModel.startEditing(category) }) {
                Image(systemName: "pencil")
                    .font(.system(size: IconTokens.sm))
                    .foregroundColor(ColorTokens.textSecondary)
            }
            .buttonStyle(.plain)

            Button(action: { Task { await viewModel.delete(category) } }) {
                Image(systemName: "trash")
                    .font(.system(size: IconTokens.sm))
                    .foregroundColor(ColorTokens.error)
            }
            .buttonStyle(.plain)
        }
        .padding(.vertical, SpacingTokens.md)
        .padding(.horizontal, SpacingTokens.lg)
    }
}

#Preview {
    NavigationStack {
        ManageCategoriesView(currentUserId: "preview-user-id")
    }
}
