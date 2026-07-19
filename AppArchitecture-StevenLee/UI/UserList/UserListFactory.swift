//
//  UserListFactory.swift
//  AppArchitecture-StevenLee
//
//  Created by Danniel on 20/07/26.
//

import SwiftUI

class UserListFactory: UserListBuildable {
    private let component: UserListComponent
    private lazy var cellBuilder = UserCellFactory(component: UserCellComponent(dependency: component))

    init(component: UserListComponent) {
        self.component = component
    }

    @ViewBuilder func build() -> some View {
        let viewModel: some UserListViewModelProtocol = UserListViewModel()
        UserListView(viewModel: viewModel, factory: self, favoritesService: component.favoritesService)
    }

    @ViewBuilder func buildDetail(user: User) -> some View {
        let viewModel: some UserDetailViewModelProtocol = UserDetailViewModel(
            user: user,
            favoritesService: component.favoritesService
        )
        UserDetailView(viewModel: viewModel)
    }

    @ViewBuilder func buildCell(user: User, isFavorite: Bool, onTap: @escaping () -> Void) -> some View {
        cellBuilder.buildCell(user: user, isFavorite: isFavorite, onTap: onTap)
    }
}
