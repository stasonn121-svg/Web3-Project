//
//  AppFeature.swift
//  Web3Project
//
//  Created by Станислав Борисов on 21.12.2025.
//
//

import Foundation
import ComposableArchitecture

@Reducer
struct AppFeature {
    @ObservableState
    struct State: Equatable {
        var wallet = WalletFeature.State()
        var transactionHistory = TransactionHistoryFeature.State()
        var settings = SettingsFeature.State()
    }
    
    enum Action {
        case wallet(WalletFeature.Action)
        case transactionHistory(TransactionHistoryFeature.Action)
        case settings(SettingsFeature.Action)
        case transactionSaved
    }
    
    var body: some ReducerOf<Self> {
        Scope(state: \.wallet, action: \.wallet) {
            WalletFeature()
        }
        
        Scope(state: \.transactionHistory, action: \.transactionHistory) {
            TransactionHistoryFeature()
        }
        
        Scope(state: \.settings, action: \.settings) {
            SettingsFeature()
        }
        
        Reduce { state, action in
            // Обновляем список транзакций после сохранения новой транзакции
            switch action {
            case .transactionSaved:
                return .send(.transactionHistory(.loadTransactions))
            default:
                return .none
            }
        }
    }
}
