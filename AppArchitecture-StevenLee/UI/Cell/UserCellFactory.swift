//
//  UserCellFactory.swift
//  AppArchitecture-StevenLee
//
//  Created by Danniel on 20/07/26.
//

import SwiftUI

class UserCellFactory: UserCellBuildable {
    private let component: UserCellComponent

    init(component: UserCellComponent) {
        self.component = component
    }

    @ViewBuilder func buildCell(user: User, isFavorite: Bool, onTap: @escaping () -> Void) -> some View {
        let viewModel: some UserCellViewModelProtocol = UserCellViewModel(user: user, isFavorite: isFavorite, onTap: onTap)
        UserCellView(viewModel: viewModel)
    }
}
