//
//  Transaction+CoreDataClass.swift
//  Web3Project
//
//  Created by Станислав Борисов on 21.12.2025.
//
//

import Foundation
import CoreData

@objc(Transaction)
public class Transaction: NSManagedObject {
    
    // Helper функции для работы со статусом транзакции
    func getStatus() -> TransactionStatus {
        return TransactionStatus(rawValue: status ?? "pending") ?? .pending
    }
    
    func setStatus(_ newStatus: TransactionStatus) {
        status = newStatus.rawValue
    }
}

enum TransactionStatus: String, Codable {
    case pending = "pending"
    case confirmed = "confirmed"
    case failed = "failed"
    
    var localizedString: String {
        switch self {
        case .pending:
            return "Ожидание"
        case .confirmed:
            return "Подтверждена"
        case .failed:
            return "Ошибка"
        }
    }
}

