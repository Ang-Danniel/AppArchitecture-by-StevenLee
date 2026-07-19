//
//  UserListView.swift
//  AppArchitecture-StevenLee
//
//  Created by Danniel on 19/07/26.
//

import SwiftUI
import Combine

struct UserListView<ViewModel: UserListViewModelProtocol>: View {
    @ObservedObject private var viewModel: ViewModel
    @State private var selectedUser: User?

    init(viewModel: ViewModel) {
        self.viewModel = viewModel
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
                    Button {
                        selectedUser = user
                    } label: {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(user.name).font(.headline)
                            Text(user.email).font(.subheadline).foregroundStyle(.secondary)
                        }
                    }
                    .foregroundStyle(.primary)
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
            // MARK: - Here we push other view
            UserDetailView(viewModel: UserDetailViewModel(user: user))
        }
    }
}

#Preview("List") {
    @MainActor
    class MockUserViewModel: UserListViewModelProtocol {
        @Published var state: ViewState<[User]> = .loaded([
            User(id: UUID(), name: "Alice", email: "alice@example.com"),
            User(id: UUID(), name: "Bob",   email: "bob@example.com"),
        ])

        func loadUsers() async {}
    }

    return UserListView(viewModel: MockUserViewModel())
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
