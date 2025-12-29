//
//  TransactionDetailFeature.swift
//  Web3Project
//
//  Created by Станислав Борисов on 21.12.2025.
//

import Foundation
import ComposableArchitecture

@Reducer
struct TransactionDetailFeature {
    @ObservableState
    struct State: Equatable {
        let id: String
        var transaction: Transaction
        var copiedField: String?
        
        init(transaction: Transaction) {
            self.id = transaction.id
            self.transaction = transaction
            self.copiedField = nil
        }
        
        static func == (lhs: State, rhs: State) -> Bool {
            return lhs.id == rhs.id && lhs.copiedField == rhs.copiedField
        }
    }
    
    enum Action {
        case copyTapped(String)
        case copyMessageShown(String)
        case copyMessageCleared
    }
    
    var body: some ReducerOf<Self> {
        Reduce { state, action in
            switch action {
            case let .copyTapped(field):
                return .send(.copyMessageShown(field))
                
            case let .copyMessageShown(field):
                state.copiedField = field
                return .run { send in
                    try await Task.sleep(nanoseconds: 2_000_000_000) // 2 секунды
                    await send(.copyMessageCleared)
                }
                
            case .copyMessageCleared:
                state.copiedField = nil
                return .none
            }
        }
    }
}

