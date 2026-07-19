//
//  UserListBuildable.swift
//  AppArchitecture-StevenLee
//
//  Created by Danniel on 20/07/26.
//

import SwiftUI

protocol UserListBuildable {
    associatedtype Screen: View
    associatedtype DetailScreen: View
    associatedtype CellContent: View
    @ViewBuilder @MainActor func build() -> Screen
    @ViewBuilder @MainActor func buildDetail(user: User) -> DetailScreen
    @ViewBuilder @MainActor func buildCell(user: User, isFavorite: Bool, onTap: @escaping () -> Void) -> CellContent
}
