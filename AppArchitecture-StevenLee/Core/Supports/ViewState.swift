//
//  ViewState.swift
//  AppArchitecture-StevenLee
//
//  Created by Danniel on 19/07/26.
//

enum ViewState<T> {
    case idle
    case loading
    case loaded(T)
    case error(String)
}
