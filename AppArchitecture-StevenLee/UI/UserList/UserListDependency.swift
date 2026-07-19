//
//  UserListDependency.swift
//  AppArchitecture-StevenLee
//
//  Created by Danniel on 20/07/26.
//

protocol UserListDependency {
    var favoritesService: FavoritesService { get }
}
