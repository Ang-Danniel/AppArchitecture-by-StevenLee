//
//  UserListComponent.swift
//  AppArchitecture-StevenLee
//
//  Created by Danniel on 20/07/26.
//

class UserListComponent: UserListDependency, UserCellDependency {
    let favoritesService: FavoritesService

    init(dependency: UserListDependency) {
        self.favoritesService = dependency.favoritesService
    }
}
