//
//  UserListViewModelProtocol.swift
//  AppArchitecture-StevenLee
//
//  Created by Danniel on 20/07/26.
//

import SwiftUI
import Combine

protocol UserListViewModelProtocol: ObservableObject {
    var state: ViewState<[User]> { get set }
    func loadUsers() async
}
