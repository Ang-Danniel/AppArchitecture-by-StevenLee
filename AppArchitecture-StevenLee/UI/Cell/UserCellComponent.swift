//
//  UserCellComponent.swift
//  AppArchitecture-StevenLee
//
//  Created by Danniel on 20/07/26.
//

class UserCellComponent: UserCellDependency {
    let favoritesService: FavoritesService

    init(dependency: UserCellDependency) {
        self.favoritesService = dependency.favoritesService
    }
}
