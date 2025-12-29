//
//  TransactionHistoryFeature.swift
//  Web3Project
//
//  Created by Станислав Борисов on 21.12.2025.
//
//

import Foundation
import ComposableArchitecture

@Reducer
struct TransactionHistoryFeature {
    @ObservableState
    struct State: Equatable {
        var transactions: [Transaction] = []
        var selectedTransaction: Transaction?
        var isLoading: Bool = false
        
        // Кастомная реализация Equatable для правильного сравнения
        static func == (lhs: State, rhs: State) -> Bool {
            return lhs.transactions.count == rhs.transactions.count &&
                   lhs.isLoading == rhs.isLoading &&
                   lhs.selectedTransaction?.txHash == rhs.selectedTransaction?.txHash
        }
    }
    
    enum Action {
        case onAppear
        case loadTransactions
        case transactionsLoaded([Transaction])
        case transactionTapped(Transaction)
        case transactionSelected(Transaction)
        case transactionDeselected
    }
    
    @Dependency(\.transactionService) var transactionService
    
    var body: some ReducerOf<Self> {
        Reduce { state, action in
            switch action {
            case .onAppear:
                return .send(.loadTransactions)
                
            case .loadTransactions:
                state.isLoading = true
                print("🔄 TransactionHistoryFeature: Загрузка транзакций...")
                return .run { send in
                    let transactions = await MainActor.run {
                        transactionService.getAllTransactions()
                    }
                    print("📦 TransactionHistoryFeature: Получено \(transactions.count) транзакций")
                    await send(.transactionsLoaded(transactions))
                }
                
            case let .transactionsLoaded(transactions):
                print("✅ TransactionHistoryFeature: Обновление состояния с \(transactions.count) транзакциями")
                print("📝 Текущее состояние: transactions.count = \(state.transactions.count), isLoading = \(state.isLoading)")
                state.transactions = transactions
                state.isLoading = false
                print("📝 Новое состояние: transactions.count = \(state.transactions.count), isLoading = \(state.isLoading)")
                // Принудительно проверяем, что состояние обновилось
                if transactions.isEmpty {
                    print("⚠️ ВНИМАНИЕ: Загружено 0 транзакций, но транзакции должны быть в БД!")
                }
                return .none
                
            case let .transactionTapped(transaction):
                return .send(.transactionSelected(transaction))
                
            case let .transactionSelected(transaction):
                state.selectedTransaction = transaction
                return .none
                
            case .transactionDeselected:
                state.selectedTransaction = nil
                return .none
            }
        }
    }
}
