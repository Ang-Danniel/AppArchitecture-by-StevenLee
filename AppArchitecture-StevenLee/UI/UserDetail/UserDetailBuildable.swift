//
//  UserDetailBuildable.swift
//  AppArchitecture-StevenLee
//
//  Created by Danniel on 20/07/26.
//

import SwiftUI

protocol UserDetailBuildable {
    associatedtype Screen: View
    associatedtype CellContent: View
    @ViewBuilder @MainActor func build(user: User) -> Screen
    @ViewBuilder @MainActor func buildCell(user: User, onTap: @escaping () -> Void) -> CellContent
}
