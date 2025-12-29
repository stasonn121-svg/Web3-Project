//
//  WalletFeature.swift
//  Web3Project
//
//  Created by Станислав Борисов on 21.12.2025.
//

import Foundation
import ComposableArchitecture

@Reducer
struct WalletFeature {
    @ObservableState
    struct State: Equatable {
        var hasWallet: Bool = false
        var walletAddress: String = ""
        var balance: String = ""
        var isLoading: Bool = false
        var isLoadingBalance: Bool = false
        var balanceError: String?
    }
    
    enum Action {
        case onAppear
        case checkWalletStatus
        case loadBalance
        case balanceLoaded(String)
        case balanceError(String)
    }
    
    @Dependency(\.walletService) var walletService
    
    var body: some ReducerOf<Self> {
        Reduce { state, action in
            switch action {
            case .onAppear:
                return .run { send in
                    await send(.checkWalletStatus)
                }
                
            case .checkWalletStatus:
                let hasWallet = walletService.hasWallet()
                let address = walletService.getAddress() ?? ""
                state.hasWallet = hasWallet
                state.walletAddress = address
                if hasWallet && !address.isEmpty {
                    return .send(.loadBalance)
                }
                return .none
                
            case .loadBalance:
                guard !state.walletAddress.isEmpty else {
                    return .none
                }
                state.isLoadingBalance = true
                state.balanceError = nil
                return .run { [address = state.walletAddress] send in
                    do {
                        let balance = try await walletService.getBalance(address: address)
                        await send(.balanceLoaded(balance))
                    } catch {
                        await send(.balanceError(error.localizedDescription))
                    }
                }
                
            case let .balanceLoaded(balance):
                state.balance = balance
                state.isLoadingBalance = false
                state.balanceError = nil
                return .none
                
            case let .balanceError(error):
                state.balanceError = error
                state.isLoadingBalance = false
                state.balance = ""
                return .none
            }
        }
    }
}

