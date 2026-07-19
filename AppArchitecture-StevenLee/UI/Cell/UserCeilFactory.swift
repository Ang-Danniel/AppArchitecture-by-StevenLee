//
//  UserDetailFactory.swift
//  AppArchitecture-StevenLee
//
//  Created by Danniel on 20/07/26.
//

import SwiftUI

class UserCellFactory: UserCellBuildable {
    @ViewBuilder @MainActor func buildCell(user: User, onTap: @escaping () -> Void) -> some View {
        let viewModel: some UserCellViewModelProtocol = UserCellViewModel(user: user, onTap: onTap)
        UserCellView(viewModel: viewModel)
    }
}
