import SwiftUI

struct ManageCategoriesView: View {
    @StateObject private var viewModel = ManageCategoriesViewModel()
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 0) {
            if viewModel.categories.isEmpty {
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
        .sheet(isPresented: $viewModel.showModal) {
            CategoryEditModal(
                isEditing: viewModel.isEditing,
                name: $viewModel.modalName,
                color: $viewModel.modalColor,
                canSave: viewModel.canSave,
                onSave: { viewModel.save() },
                onCancel: { viewModel.cancelModal() }
            )
            .presentationDetents([.height(220)])
            .presentationBackground(ColorTokens.backgroundPrimary)
            .presentationDragIndicator(.visible)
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

    private func categoryRow(_ category: CustomCategory) -> some View {
        HStack(spacing: SpacingTokens.md) {
            Circle()
                .fill(category.color)
                .frame(width: 12, height: 12)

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

            Button(action: { viewModel.delete(category) }) {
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
        ManageCategoriesView()
    }
}
