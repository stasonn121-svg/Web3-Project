//
//  TransactionService.swift
//  Web3Project
//
//  Created by Станислав Борисов on 21.12.2025.
//
//

import Foundation
import CoreData

struct TransactionService {
    let context: NSManagedObjectContext
    
    init(context: NSManagedObjectContext) {
        self.context = context
        print("🔧 TransactionService создан с NSManagedObjectContext: \(Unmanaged.passUnretained(context).toOpaque())")
    }
    
    /// Сохранение транзакции
    func saveTransaction(
        hash: String,
        fromAddress: String,
        toAddress: String,
        amount: String,
        amountWei: String,
        gasPrice: String,
        gasLimit: String,
        nonce: String,
        network: String = "sepolia"
    ) throws {
        _ = Transaction(
            context: context,
            txHash: hash,
            fromAddress: fromAddress,
            toAddress: toAddress,
            amount: amount,
            amountWei: amountWei,
            gasPrice: gasPrice,
            gasLimit: gasLimit,
            nonce: nonce,
            status: .pending,
            network: network
        )
        
        print("💾 Сохранение транзакции: \(hash)")
        try context.save()
        print("✅ Транзакция успешно сохранена: \(hash)")
        
        // Проверяем, что транзакция действительно сохранена
        let allTransactions = getAllTransactions()
        print("📊 Всего транзакций в БД: \(allTransactions.count)")
        if let savedTransaction = allTransactions.first(where: { $0.txHash == hash }) {
            print("✅ Транзакция найдена в БД: \(savedTransaction.txHash)")
        } else {
            print("⚠️ Транзакция не найдена в БД после сохранения!")
        }
    }
    
    /// Получение всех транзакций
    func getAllTransactions() -> [Transaction] {
        print("🔍 getAllTransactions вызван с NSManagedObjectContext: \(Unmanaged.passUnretained(context).toOpaque())")
        let request: NSFetchRequest<Transaction> = Transaction.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(key: "date", ascending: false)]
        
        do {
            let transactions = try context.fetch(request)
            print("📋 Загружено транзакций из БД: \(transactions.count)")
            if transactions.isEmpty {
                print("⚠️ ВНИМАНИЕ: getAllTransactions вернул пустой массив!")
            } else {
                for (index, transaction) in transactions.enumerated() {
                    print("  \(index + 1). Hash: \(transaction.txHash), Amount: \(transaction.amount) ETH, Date: \(transaction.date)")
                }
            }
            return transactions
        } catch {
            print("❌ Ошибка получения транзакций: \(error)")
            print("❌ Детали ошибки: \(error.localizedDescription)")
            return []
        }
    }
    
    /// Получение транзакции по хэшу
    func getTransaction(by hash: String) -> Transaction? {
        let request: NSFetchRequest<Transaction> = Transaction.fetchRequest()
        request.predicate = NSPredicate(format: "txHash == %@", hash)
        request.fetchLimit = 1
        
        do {
            return try context.fetch(request).first
        } catch {
            print("Ошибка получения транзакции: \(error)")
            return nil
        }
    }
    
    /// Обновление статуса транзакции
    func updateTransactionStatus(hash: String, status: TransactionStatus, blockNumber: String? = nil) {
        guard let transaction = getTransaction(by: hash) else { return }
        
        transaction.setStatus(status)
        if let blockNumber = blockNumber {
            transaction.blockNumber = blockNumber
        }
        
        do {
            try context.save()
        } catch {
            print("Ошибка обновления транзакции: \(error)")
        }
    }
    
    /// Удаление транзакции
    func deleteTransaction(_ transaction: Transaction) {
        context.delete(transaction)
        
        do {
            try context.save()
        } catch {
            print("Ошибка удаления транзакции: \(error)")
        }
    }
}
