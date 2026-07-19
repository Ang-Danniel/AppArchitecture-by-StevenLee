//
//  UserDetailViewModelProtocol.swift
//  AppArchitecture-StevenLee
//
//  Created by Danniel on 20/07/26.
//

import Combine

protocol UserDetailViewModelProtocol: ObservableObject {
    var user: User { get }
    var isFavorite: Bool { get }
    func toggleFavorite()
}
