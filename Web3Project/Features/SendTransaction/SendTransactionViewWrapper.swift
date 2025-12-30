//
//  SendTransactionViewWrapper.swift
//  Web3Project
//
//  Created by Станислав Борисов on 21.12.2025.
//

import SwiftUI
import CoreData
import ComposableArchitecture

struct SendTransactionViewWrapper: View {
    @Environment(\.dismiss) var dismiss
    @Environment(\.managedObjectContext) private var viewContext
    
    var body: some View {
        SendTransactionView(
            store: Store(initialState: SendTransactionFeature.State()) {
                SendTransactionFeature()
            } withDependencies: {
                print("🔍 SendTransactionViewWrapper: NSManagedObjectContext: \(Unmanaged.passUnretained(viewContext).toOpaque())")
                $0.transactionService = TransactionService(context: viewContext)
            }
        )
    }
}

