//
//  TransactionDetailView.swift
//  Web3Project
//
//  Created by Станислав Борисов on 21.12.2025.
//
//

import SwiftUI
import ComposableArchitecture
import Perception
import UIKit

struct TransactionDetailView: View {
    @ComposableArchitecture.Bindable var store: StoreOf<TransactionDetailFeature>
    
    var body: some View {
        WithPerceptionTracking {
            ScrollView {
                VStack(spacing: 25) {
                    statusHeader
                    
                    amountCard
                    
                    addressesSection
                    
                    transactionDetailsSection
                    
                    if let blockNumber = store.transaction.blockNumber {
                        blockNumberCard(blockNumber)
                    }
                }
                .padding()
            }
            .navigationTitle("Детали транзакции")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
    
    private var statusHeader: some View {
        WithPerceptionTracking {
            VStack(spacing: 15) {
                Image(systemName: statusIcon)
                    .font(.system(size: 60))
                    .foregroundColor(statusColor)
                
                Text(statusText)
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(statusColor)
            }
        }
    }
    
    private var statusIcon: String {
        switch store.transaction.getStatus() {
        case .pending:
            return "clock.fill"
        case .confirmed:
            return "checkmark.circle.fill"
        case .failed:
            return "xmark.circle.fill"
        }
    }
    
    private var statusColor: Color {
        switch store.transaction.getStatus() {
        case .pending:
            return .orange
        case .confirmed:
            return .green
        case .failed:
            return .red
        }
    }
    
    private var statusText: String {
        switch store.transaction.getStatus() {
        case .pending:
            return "Ожидание подтверждения"
        case .confirmed:
            return "Транзакция подтверждена"
        case .failed:
            return "Транзакция не выполнена"
        }
    }
    
    private var amountCard: some View {
        WithPerceptionTracking {
            VStack(spacing: 10) {
                Text("Сумма")
                    .font(.headline)
                    .foregroundColor(.secondary)
                
                Text("\(store.transaction.amount) ETH")
                    .font(.system(.title, design: .monospaced))
                    .fontWeight(.bold)
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(Color.blue.opacity(0.1))
            .cornerRadius(12)
        }
    }
    
    private var addressesSection: some View {
        WithPerceptionTracking {
            VStack(spacing: 15) {
                detailCard(
                    title: "От",
                    value: store.transaction.fromAddress,
                    onCopy: { store.send(.copyTapped("from")) }
                )
                
                detailCard(
                    title: "К",
                    value: store.transaction.toAddress,
                    onCopy: { store.send(.copyTapped("to")) }
                )
            }
        }
    }
    
    private var transactionDetailsSection: some View {
        WithPerceptionTracking {
            VStack(spacing: 15) {
                detailCard(
                    title: "Хэш транзакции",
                    value: store.transaction.txHash,
                    onCopy: { store.send(.copyTapped("hash")) }
                )
                
                detailRow(title: "Nonce", value: store.transaction.nonce)
                detailRow(title: "Gas Price", value: "\(store.transaction.gasPrice) Wei")
                detailRow(title: "Gas Limit", value: store.transaction.gasLimit)
                detailRow(title: "Сеть", value: store.transaction.network.capitalized)
                detailRow(title: "Дата", value: formattedDate(store.transaction.date))
            }
        }
    }
    
    private func blockNumberCard(_ blockNumber: String) -> some View {
        WithPerceptionTracking {
            detailCard(
                title: "Номер блока",
                value: blockNumber,
                onCopy: { store.send(.copyTapped("block")) }
            )
        }
    }
    
    @ViewBuilder
    private func detailCard(title: String, value: String, onCopy: @escaping () -> Void) -> some View {
        WithPerceptionTracking {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Text(title)
                        .font(.headline)
                        .foregroundColor(.secondary)
                    Spacer()
                    Button(action: {
                        UIPasteboard.general.string = value
                        onCopy()
                    }) {
                        Image(systemName: "doc.on.doc")
                            .foregroundColor(.blue)
                    }
                }
                
                Text(value)
                    .font(.system(.body, design: .monospaced))
                    .textSelection(.enabled)
                
                if let copiedField = store.copiedField, copiedField == title.lowercased() {
                    CopyMessageView("Скопировано")
                }
            }
            .padding()
            .background(Color.gray.opacity(0.1))
            .cornerRadius(10)
        }
    }
    
    private func detailRow(title: String, value: String) -> some View {
        WithPerceptionTracking {
            HStack {
                Text(title)
                    .font(.headline)
                    .foregroundColor(.secondary)
                Spacer()
                Text(value)
                    .font(.system(.body, design: .monospaced))
            }
            .padding()
            .background(Color.gray.opacity(0.05))
            .cornerRadius(8)
        }
    }
    
    private func formattedDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .long
        formatter.timeStyle = .medium
        formatter.locale = Locale(identifier: "ru_RU")
        return formatter.string(from: date)
    }
}

#Preview {
    let context = CoreDataStack.shared.viewContext
    let transaction = Transaction(
        context: context,
        txHash: "0x1234567890abcdef",
        fromAddress: "0x1111111111111111111111111111111111111111",
        toAddress: "0x2222222222222222222222222222222222222222",
        amount: "0.1",
        amountWei: "100000000000000000",
        gasPrice: "20000000000",
        gasLimit: "21000",
        nonce: "0"
    )
    
    return NavigationStack {
        TransactionDetailView(
            store: Store(initialState: TransactionDetailFeature.State(transaction: transaction)) {
                TransactionDetailFeature()
            }
        )
    }
}
