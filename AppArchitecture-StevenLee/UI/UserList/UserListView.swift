//
//  UserListView.swift
//  AppArchitecture-StevenLee
//
//  Created by Danniel on 20/07/26.
//

import SwiftUI
import Combine

struct UserListView<ViewModel: UserListViewModelProtocol, Factory: UserListBuildable>: View {
    @ObservedObject private var viewModel: ViewModel
    @State private var selectedUser: User?
    private let factory: Factory
    private let favoritesService: FavoritesService

    init(viewModel: ViewModel, factory: Factory, favoritesService: FavoritesService) {
        self.viewModel = viewModel
        self.factory = factory
        self.favoritesService = favoritesService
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
                    factory.buildCell(
                        user: user,
                        isFavorite: favoritesService.isFavorite(userID: user.id),
                        onTap: { selectedUser = user }
                    )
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
            factory.buildDetail(user: user)
        }
    }
}

// MARK: - Preview

#Preview("List") {
    @MainActor
    class MockUserViewModel: UserListViewModelProtocol {
        @Published var state: ViewState<[User]> = .loaded([
            User(id: UUID(), name: "Alice", email: "alice@example.com"),
            User(id: UUID(), name: "Bob",   email: "bob@example.com"),
        ])

        func loadUsers() async {}
    }

    @MainActor
    class MockUserDetailViewModel: UserDetailViewModelProtocol {
        let user = User(id: UUID(), name: "Alice", email: "alice@example.com")
        @Published var isFavorite: Bool = false

        func toggleFavorite() { isFavorite.toggle() }
    }

    @MainActor
    class PreviewDependency: UserListDependency {
        let favoritesService: FavoritesService = FavoritesService()
    }
    let dependency = PreviewDependency()
    let component = UserListComponent(dependency: dependency)
    let factory = UserListFactory(component: component)
    return UserListView(viewModel: MockUserViewModel(), factory: factory, favoritesService: dependency.favoritesService)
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
    UserCellView(
        viewModel: UserCellViewModel(
            user: User(id: UUID(), name: "Alice", email: "alice@example.com"),
            isFavorite: true,
            onTap: {}
        )
    )
}
