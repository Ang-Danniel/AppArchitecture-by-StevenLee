//
//  UserListView.swift
//  AppArchitecture-StevenLee
//
//  Created by Danniel on 19/07/26.
//

import SwiftUI

struct UserListView: View {
    @StateObject var viewModel: UserListViewModel = UserListViewModel()
    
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
                    VStack(alignment: .leading, spacing: 4) {
                        Text(user.name).font(.headline)
                        Text(user.email).font(.subheadline).foregroundStyle(.secondary)
                    }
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
    }
}

#Preview {
    NavigationStack {
        UserListView()
    }
}
