//
//  UserListView.swift
//  AppArchitecture-StevenLee
//
//  Created by Danniel on 19/07/26.
//

import SwiftUI
import Combine

struct UserListView<ViewModel: UserListViewModelProtocol, Factory: UserDetailBuildable>: View {
    @ObservedObject private var viewModel: ViewModel
    @State private var selectedUser: User?
    private let factory: Factory

    init(viewModel: ViewModel, factory: Factory) {
        self.viewModel = viewModel
        self.factory = factory
    }

    var body: some View {
        Group {
            switch viewModel.state {
            case .idle:
                Button("Load Users") {
                    Task { await viewModel.loadUsers() }
                }

            case .loading:
                ProgressView("Loading…")

            case .loaded(let users):
                List(users) { user in
                    factory.buildCell(user: user, onTap: { selectedUser = user })
                }

            case .error(let message):
                VStack(spacing: 12) {
                    Image(systemName: "exclamationmark.triangle")
                        .font(.largeTitle)
                        .foregroundStyle(.red)
                    Text(message)
                        .multilineTextAlignment(.center)
                    Button("Retry") {
                        Task { await viewModel.loadUsers() }
                    }
                }
                .padding()
            }
        }
        .navigationTitle("Users")
        .task { await viewModel.loadUsers() }
        .sheet(item: $selectedUser) { user in
            factory.build(user: user)
        }
    }
}

// MARK: - Preview
#Preview("List") {
    @MainActor
    class MockUserDetailViewModel: UserDetailViewModelProtocol {
        let user = User(id: UUID(), name: "Alice", email: "alice@example.com")
        @Published var isFavorite: Bool = false

        func toggleFavorite() { isFavorite.toggle() }
    }
    @MainActor
    class MockUserViewModel: UserListViewModelProtocol {
        @Published var state: ViewState<[User]> = .loaded([
            User(id: UUID(), name: "Alice", email: "alice@example.com"),
            User(id: UUID(), name: "Bob",   email: "bob@example.com"),
        ])

        func loadUsers() async {}
    }
    @MainActor
    class MockUserDetailBuilder: UserDetailBuildable {
        private let cellFactory = UserCellFactory()

        @ViewBuilder @MainActor func build(user: User) -> some View {
            UserDetailView(viewModel: MockUserDetailViewModel())
        }

        @ViewBuilder @MainActor func buildCell(user: User, onTap: @escaping () -> Void) -> some View {
            cellFactory.buildCell(user: user, onTap: onTap)
        }
    }
    return UserListView(viewModel: MockUserViewModel(), factory: MockUserDetailBuilder())
}

#Preview("Detail") {
    @MainActor
    class MockUserDetailViewModel: UserDetailViewModelProtocol {
        let user = User(id: UUID(), name: "Alice", email: "alice@example.com")
        @Published var isFavorite: Bool = false

        func toggleFavorite() { isFavorite.toggle() }
    }
    return UserDetailView(viewModel: MockUserDetailViewModel())
}

#Preview("Cell") {
    UserCellView(viewModel: UserCellViewModel(user: User(id: UUID(), name: "Alice", email: "alice@example.com"), onTap: {}))
}
