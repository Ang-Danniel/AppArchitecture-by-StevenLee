//
//  UserCellViewModel.swift
//  AppArchitecture-StevenLee
//
//  Created by Danniel on 20/07/26.
//

import Combine

class UserCellViewModel: UserCellViewModelProtocol {
    let user: User
    @Published var isFavorite: Bool
    private let onTapAction: () -> Void

    init(user: User, isFavorite: Bool, onTap: @escaping () -> Void) {
        self.user = user
        self.isFavorite = isFavorite
        self.onTapAction = onTap
    }

    func onTap() {
        onTapAction()
    }
}
