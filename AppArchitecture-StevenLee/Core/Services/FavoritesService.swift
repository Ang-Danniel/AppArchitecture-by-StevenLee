//
//  FavoriteService.swift
//  AppArchitecture-StevenLee
//
//  Created by Danniel on 20/07/26.
//

import SwiftUI
import Foundation

@Observable
class FavoritesService: FavoritesServiceProtocol {
    private var favoriteIDs: Set<UUID> = []

    func isFavorite(userID: UUID) -> Bool {
        favoriteIDs.contains(userID)
    }

    func toggleFavorite(userID: UUID) {
        if favoriteIDs.contains(userID) {
            favoriteIDs.remove(userID)
        } else {
            favoriteIDs.insert(userID)
        }
    }
}
