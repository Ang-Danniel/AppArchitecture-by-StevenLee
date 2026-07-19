//
//  FavoritesServiceProtocol.swift
//  AppArchitecture-StevenLee
//
//  Created by Danniel on 20/07/26.
//

import Foundation

protocol FavoritesServiceProtocol {
    func isFavorite(userID: UUID) -> Bool
    func toggleFavorite(userID: UUID)
}
