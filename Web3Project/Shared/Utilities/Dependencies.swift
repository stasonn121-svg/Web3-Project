//
//  Dependencies.swift
//  Web3Project
//
//  Created by Станислав Борисов on 21.12.2025.
//
//

import Foundation
import ComposableArchitecture
import CoreData

extension DependencyValues {
    var walletService: WalletService {
        get { self[WalletServiceKey.self] }
        set { self[WalletServiceKey.self] = newValue }
    }
    
    var transactionService: TransactionService {
        get { self[TransactionServiceKey.self] }
        set { self[TransactionServiceKey.self] = newValue }
    }
}

private struct WalletServiceKey: DependencyKey {
    static let liveValue = WalletService()
}

private struct TransactionServiceKey: DependencyKey {
    static var liveValue: TransactionService {
        // Это значение не будет использоваться напрямую
        // TransactionService будет создаваться с NSManagedObjectContext из environment
        fatalError("TransactionService должен быть создан с NSManagedObjectContext из environment")
    }
}
