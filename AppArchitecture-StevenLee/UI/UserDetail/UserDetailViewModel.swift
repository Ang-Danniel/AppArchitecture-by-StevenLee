//
//  UserDetailViewModel.swift
//  AppArchitecture-StevenLee
//
//  Created by Danniel on 20/07/26.
//

import Combine

class UserDetailViewModel: UserDetailViewModelProtocol {
    let user: User
    @Published var isFavorite: Bool = false

    init(user: User) {
        self.user = user
    }

    func toggleFavorite() {
        isFavorite.toggle()
    }
}
