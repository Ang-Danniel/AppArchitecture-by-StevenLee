//
//  UserCellViewModel.swift
//  AppArchitecture-StevenLee
//
//  Created by Danniel on 20/07/26.
//

import Combine

class UserCellViewModel: UserCellViewModelProtocol {
    let user: User
    private let onTapAction: () -> Void

    init(user: User, onTap: @escaping () -> Void) {
        self.user = user
        self.onTapAction = onTap
    }

    func onTap() {
        onTapAction()
    }
}
