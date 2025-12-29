//
//  SendTransactionFeature.swift
//  Web3Project
//
//  Created by Станислав Борисов on 21.12.2025.
//
//

import Foundation
import ComposableArchitecture

@Reducer
struct SendTransactionFeature {
    @ObservableState
    struct State: Equatable {        
        var toAddress: String = ""
        var amount: String = ""
        var isLoading: Bool = false
        var errorMessage: String?
        var transactionHash: String?
        var transactionData: WalletService.TransactionData?
        var showSuccess: Bool = false
    }
    
    enum Action {
        case toAddressChanged(String)
        case amountChanged(String)
        case sendTapped
        case transactionSent(WalletService.TransactionData)
        case transactionError(String)
        case dismissSuccess
    }
    
    @Dependency(\.walletService) var walletService
    @Dependency(\.transactionService) var transactionService
    
    var body: some ReducerOf<Self> {
        Reduce { state, action in
            switch action {
            case let .toAddressChanged(address):
                state.toAddress = address
                state.errorMessage = nil
                return .none
                
            case let .amountChanged(amount):
                state.amount = amount
                state.errorMessage = nil
                return .none
                
            case .sendTapped:
                // Валидация
                guard !state.toAddress.trimmingCharacters(in: .whitespaces).isEmpty else {
                    state.errorMessage = "Введите адрес получателя"
                    return .none
                }
                
                guard !state.amount.trimmingCharacters(in: .whitespaces).isEmpty,
                      let amountValue = Double(state.amount),
                      amountValue > 0 else {
                    state.errorMessage = "Введите корректную сумму"
                    return .none
                }
                
                state.isLoading = true
                state.errorMessage = nil
                state.transactionHash = nil
                
                return .run { [toAddress = state.toAddress, amount = state.amount] send in
                    do {
                        let txData = try await walletService.sendTransaction(
                            to: toAddress,
                            amount: amount
                        )
                        await send(.transactionSent(txData))
                    } catch {
                        await send(.transactionError(error.localizedDescription))
                    }
                }
                
            case let .transactionSent(txData):
                state.transactionHash = txData.hash
                state.transactionData = txData
                state.isLoading = false
                state.showSuccess = true
                
                // Сохраняем транзакцию в БД
                return .run { send in
                    do {
                        print("💾 SendTransactionFeature: Начинаем сохранение транзакции \(txData.hash)")
                        try await MainActor.run {
                            try transactionService.saveTransaction(
                                hash: txData.hash,
                                fromAddress: txData.fromAddress,
                                toAddress: txData.toAddress,
                                amount: txData.amount,
                                amountWei: txData.amountWei,
                                gasPrice: txData.gasPrice,
                                gasLimit: txData.gasLimit,
                                nonce: txData.nonce,
                                network: "sepolia"
                            )
                            print("✅ SendTransactionFeature: Транзакция успешно сохранена в БД: \(txData.hash)")
                        }
                    } catch {
                        print("❌ SendTransactionFeature: Ошибка сохранения транзакции: \(error)")
                        print("❌ Детали ошибки: \(error.localizedDescription)")
                    }
                }
                
            case let .transactionError(error):
                state.errorMessage = error
                state.isLoading = false
                return .none
                
            case .dismissSuccess:
                state.showSuccess = false
                state.toAddress = ""
                state.amount = ""
                state.transactionHash = nil
                return .none
            }
        }
    }
}
