//
//  WalletKeysFeature.swift
//  Web3Project
//
//  Created by Станислав Борисов on 21.12.2025.
//

import Foundation
import ComposableArchitecture
import UIKit

@Reducer
struct WalletKeysFeature {
    @ObservableState
    struct State: Equatable {
        var privateKey: String = ""
        var address: String = ""
        var showPrivateKey: Bool = false
        var copyMessage: String = ""
    }
    
    enum Action {
        case onAppear
        case showPrivateKeyTapped
        case copyPrivateKeyTapped
        case copyAddressTapped
        case keysLoaded(String, String)
        case copyMessageShown(String)
        case copyMessageCleared
    }
    
    @Dependency(\.walletService) var walletService
    
    var body: some ReducerOf<Self> {
        Reduce { state, action in
            switch action {
            case .onAppear:
                if let address = walletService.getAddress() {
                    return .send(.keysLoaded("", address))
                } else {
                    return .none
                }
                
            case .showPrivateKeyTapped:
                if let privateKey = walletService.getPrivateKey(),
                   let address = walletService.getAddress() {
                    return .send(.keysLoaded(privateKey, address))
                } else {
                    return .none
                }
                
            case .copyPrivateKeyTapped:
                UIPasteboard.general.string = state.privateKey
                return .send(.copyMessageShown("Приватный ключ скопирован"))
                
            case .copyAddressTapped:
                UIPasteboard.general.string = state.address
                return .send(.copyMessageShown("Адрес скопирован"))
                
            case let .keysLoaded(privateKey, address):
                state.privateKey = privateKey
                state.address = address
                state.showPrivateKey = !privateKey.isEmpty
                return .none
                
            case let .copyMessageShown(message):
                state.copyMessage = message
                return .run { send in
                    try await Task.sleep(nanoseconds: 2_000_000_000) // 2 секунды
                    await send(.copyMessageCleared)
                }
                
            case .copyMessageCleared:
                state.copyMessage = ""
                return .none
            }
        }
    }
}

