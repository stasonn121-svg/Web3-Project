//
//  SettingsFeature.swift
//  Web3Project
//
//  Created by Станислав Борисов on 21.12.2025.
//

import Foundation
import ComposableArchitecture

@Reducer
struct SettingsFeature {
    @ObservableState
    struct State: Equatable {
        var hasWallet: Bool = false
    }
    
    enum Action {
        case onAppear
        case walletStatusChecked(Bool)
        case deleteWalletTapped
        case walletDeleted
    }
    
    @Dependency(\.walletService) var walletService
    
    var body: some ReducerOf<Self> {
        Reduce { state, action in
            switch action {
            case .onAppear:
                let hasWallet = walletService.hasWallet()
                return .send(.walletStatusChecked(hasWallet))
                
            case let .walletStatusChecked(hasWallet):
                state.hasWallet = hasWallet
                return .none
                
            case .deleteWalletTapped:
                if walletService.deleteWallet() {
                    return .send(.walletDeleted)
                }
                return .none
                
            case .walletDeleted:
                state.hasWallet = false
                return .none
            }
        }
    }
}


