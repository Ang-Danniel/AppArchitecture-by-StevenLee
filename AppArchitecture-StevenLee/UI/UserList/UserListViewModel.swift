//
//  UserListViewModel.swift
//  AppArchitecture-StevenLee
//
//  Created by Danniel on 19/07/26.
//

import SwiftUI
import Combine

class UserListViewModel: UserListViewModelProtocol {
    @Published var state: ViewState<[User]> = .idle
    
    func loadUsers() async {
        state = .loading
        
        do {
            try await Task.sleep(for: .seconds(2))
            let users = [
                User(id: UUID(), name: "Alice", email: "alice@example.com"),
                User(id: UUID(), name: "Bob",   email: "bob@example.com"),
            ]
            state = .loaded(users)
        } catch {
            state = .error(error.localizedDescription)
        }
    }
}
