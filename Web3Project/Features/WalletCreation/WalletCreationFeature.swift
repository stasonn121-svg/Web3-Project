//
//  WalletCreationFeature.swift
//  Web3Project
//
//  Created by Станислав Борисов on 21.12.2025.
//

import Foundation
import ComposableArchitecture

@Reducer
struct WalletCreationFeature {
    @ObservableState
    struct State: Equatable {
        var mnemonic: [String] = []
        var showMnemonic: Bool = false
        var walletCreated: Bool = false
        var isLoading: Bool = false
    }
    
    enum Action {
        case generateMnemonicTapped
        case mnemonicGenerated([String])
        case confirmMnemonicTapped
        case walletCreated
        case dismiss
    }
    
    @Dependency(\.walletService) var walletService
    
    var body: some ReducerOf<Self> {
        Reduce { state, action in
            switch action {
            case .generateMnemonicTapped:
                state.isLoading = true
                let mnemonic = walletService.generateMnemonic()
                return .send(.mnemonicGenerated(mnemonic))
                
            case let .mnemonicGenerated(mnemonic):
                state.mnemonic = mnemonic
                state.showMnemonic = true
                state.isLoading = false
                return .none
                
            case .confirmMnemonicTapped:
                state.isLoading = true
                if let _ = walletService.createWallet(from: state.mnemonic) {
                    // Очищаем мнемоническую фразу из памяти
                    state.mnemonic = []
                    return .send(.walletCreated)
                }
                state.isLoading = false
                return .none
                
            case .walletCreated:
                state.walletCreated = true
                state.isLoading = false
                return .none
                
            case .dismiss:
                return .none
            }
        }
    }
}


