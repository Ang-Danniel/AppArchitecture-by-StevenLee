//
//  UserCellDepedency.swift
//  AppArchitecture-StevenLee
//
//  Created by Danniel on 20/07/26.
//

protocol UserCellDependency {
    var favoritesService: FavoritesService { get }
}
