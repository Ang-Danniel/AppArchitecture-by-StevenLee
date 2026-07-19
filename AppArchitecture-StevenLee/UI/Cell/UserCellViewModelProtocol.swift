//
//  UserCellViewModelProtocol.swift
//  AppArchitecture-StevenLee
//
//  Created by Danniel on 20/07/26.
//
import Combine

protocol UserCellViewModelProtocol: ObservableObject {
    var user: User { get }
    func onTap()
}
