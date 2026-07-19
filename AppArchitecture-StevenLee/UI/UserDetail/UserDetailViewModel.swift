//
//  UserDetailViewModel.swift
//  AppArchitecture-StevenLee
//
//  Created by Danniel on 20/07/26.
//

import Combine

class UserDetailViewModel: UserDetailViewModelProtocol {
    let user: User
    @Published var isFavorite: Bool
    private let favoritesService: FavoritesServiceProtocol

    init(user: User, favoritesService: FavoritesServiceProtocol) {
        self.user = user
        self.favoritesService = favoritesService
        self.isFavorite = favoritesService.isFavorite(userID: user.id)
    }

    func toggleFavorite() {
        favoritesService.toggleFavorite(userID: user.id)
        isFavorite = favoritesService.isFavorite(userID: user.id)
    }
}
