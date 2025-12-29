//
//  Transaction+CoreDataProperties.swift
//  Web3Project
//
//  Created by Станислав Борисов on 21.12.2025.
//
//

import Foundation
import CoreData

extension Transaction {
    
    @nonobjc public class func fetchRequest() -> NSFetchRequest<Transaction> {
        return NSFetchRequest<Transaction>(entityName: "Transaction")
    }
    
    @NSManaged public var id: String
    @NSManaged public var txHash: String
    @NSManaged public var fromAddress: String
    @NSManaged public var toAddress: String
    @NSManaged public var amount: String
    @NSManaged public var amountWei: String
    @NSManaged public var gasPrice: String
    @NSManaged public var gasLimit: String
    @NSManaged public var nonce: String
    @NSManaged public var status: String?
    @NSManaged public var date: Date
    @NSManaged public var blockNumber: String?
    @NSManaged public var network: String
    
    // Convenience initializer
    convenience init(
        context: NSManagedObjectContext,
        txHash: String,
        fromAddress: String,
        toAddress: String,
        amount: String,
        amountWei: String,
        gasPrice: String,
        gasLimit: String,
        nonce: String,
        status: TransactionStatus = .pending,
        date: Date = Date(),
        blockNumber: String? = nil,
        network: String = "sepolia"
    ) {
        self.init(context: context)
        self.id = UUID().uuidString
        self.txHash = txHash
        self.fromAddress = fromAddress
        self.toAddress = toAddress
        self.amount = amount
        self.amountWei = amountWei
        self.gasPrice = gasPrice
        self.gasLimit = gasLimit
        self.nonce = nonce
        self.status = status.rawValue
        self.date = date
        self.blockNumber = blockNumber
        self.network = network
    }
}

extension Transaction: Identifiable {
    
}

