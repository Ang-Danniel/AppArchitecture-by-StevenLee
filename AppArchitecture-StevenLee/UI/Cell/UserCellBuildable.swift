//
//  UserCellBuildable.swift
//  AppArchitecture-StevenLee
//
//  Created by Danniel on 20/07/26.
//
import SwiftUI

protocol UserCellBuildable {
    associatedtype CellContent: View
    @ViewBuilder @MainActor func buildCell(user: User, isFavorite: Bool, onTap: @escaping () -> Void) -> CellContent
}
