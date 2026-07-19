//
//  UserDetailFactory.swift
//  AppArchitecture-StevenLee
//
//  Created by Danniel on 20/07/26.
//

import SwiftUI

class UserDetailFactory: UserDetailBuildable {
    private let cellBuilder = UserCellFactory()

    @ViewBuilder @MainActor func build(user: User) -> some View {
        let viewModel: some UserDetailViewModelProtocol = UserDetailViewModel(user: user)
        UserDetailView(viewModel: viewModel)
    }

    @ViewBuilder @MainActor func buildCell(user: User, onTap: @escaping () -> Void) -> some View {
        cellBuilder.buildCell(user: user, onTap: onTap)
    }
}
