import SwiftUI

struct CreateGroupView: View {
    @StateObject private var viewModel: CreateGroupViewModel
    let onCancel: () -> Void
    let onGroupCreated: (String) -> Void

    init(
        currentUserId: String,
        groupService: GroupServiceProtocol = SupabaseGroupService(),
        onCancel: @escaping () -> Void,
        onGroupCreated: @escaping (String) -> Void
    ) {
        _viewModel = StateObject(wrappedValue: CreateGroupViewModel(
            currentUserId: currentUserId,
            groupService: groupService
        ))
        self.onCancel = onCancel
        self.onGroupCreated = onGroupCreated
    }

    var body: some View {
        VStack(spacing: SpacingTokens.lg) {
            Text("New Group")
                .bmTypography(TypographyTokens.headlineMedium)
                .foregroundColor(ColorTokens.textPrimary)

            BMTextField("Group name", text: $viewModel.name)

            BMTextField("Description (optional)", text: $viewModel.description)

            HStack(spacing: SpacingTokens.md) {
                BMButton("Cancel", style: .secondary) {
                    onCancel()
                }

                BMButton("Create", style: .primary) {
                    Task { await viewModel.createGroup() }
                }
                .disabled(!viewModel.canCreate || viewModel.isCreating)
                .opacity(viewModel.canCreate && !viewModel.isCreating ? 1 : 0.5)
            }
        }
        .padding(.horizontal, SpacingTokens.xl)
        .padding(.vertical, SpacingTokens.lg)
        .overlay {
            if viewModel.isCreating {
                ProgressView()
            }
        }
        .alert("Error", isPresented: $viewModel.showError) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(viewModel.errorMessage ?? "An unexpected error occurred.")
        }
        .onChange(of: viewModel.createdGroupId) { _, newValue in
            if let groupId = newValue {
                onGroupCreated(groupId)
            }
        }
        .presentationDetents([.height(300)])
        .presentationDragIndicator(.visible)
    }
}

#Preview {
    CreateGroupView(
        currentUserId: UUID().uuidString,
        groupService: MockGroupService(),
        onCancel: {},
        onGroupCreated: { _ in }
    )
}
