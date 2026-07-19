//
//  UserCellView.swift
//  AppArchitecture-StevenLee
//
//  Created by Danniel on 20/07/26.
//

import SwiftUI

struct UserCellView<ViewModel: UserCellViewModelProtocol>: View {
    @ObservedObject private var viewModel: ViewModel

    init(viewModel: ViewModel) {
        self.viewModel = viewModel
    }

    var body: some View {
        Button {
            viewModel.onTap()
        } label: {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(viewModel.user.name).font(.headline)
                    Text(viewModel.user.email).font(.subheadline).foregroundStyle(.secondary)
                }
                Spacer()
                if viewModel.isFavorite {
                    Image(systemName: "heart.fill").foregroundStyle(.red)
                }
            }
        }
        .foregroundStyle(.primary)
    }
}
