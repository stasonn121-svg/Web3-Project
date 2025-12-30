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
import Foundation

struct TransactionDetailView: View {
    @ComposableArchitecture.Bindable var store: StoreOf<TransactionDetailFeature>
    
    var body: some View {
        WithPerceptionTracking {
            ScrollView {
                transactionDetailContent
                    .padding()
            }
            .navigationTitle("Детали транзакции")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
    
    private var transactionDetailContent: some View {
        VStack(spacing: 25) {
            statusHeader
            amountCard
            addressesSection
            transactionDetailsSection
            blockNumberSection
        }
    }
    
    @ViewBuilder
    private var blockNumberSection: some View {
        if let blockNumber = store.transaction.blockNumber {
            blockNumberCard(blockNumber)
        }
    }
    
    private var statusHeader: some View {
        WithPerceptionTracking {
            statusHeaderContent
        }
    }
    
    private var statusHeaderContent: some View {
        VStack(spacing: 15) {
            statusIcon
            statusTitle
        }
    }
    
    private var statusIcon: some View {
        Image(systemName: statusIconName)
            .font(.system(size: 60))
            .foregroundColor(statusColor)
    }
    
    private var statusIconName: String {
        TransactionStatusStyle.iconName(for: store.transaction.getStatus())
    }
    
    private var statusColor: Color {
        TransactionStatusStyle.color(for: store.transaction.getStatus())
    }
    
    private var statusTitle: some View {
        Text(statusTitleText)
            .font(.title2)
            .fontWeight(.bold)
            .foregroundColor(statusColor)
    }
    
    private var statusTitleText: String {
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
                amountTitle
                amountValue
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(Color.blue.opacity(0.1))
            .cornerRadius(12)
        }
    }
    
    private var amountTitle: some View {
        Text("Сумма")
            .font(.headline)
            .foregroundColor(.secondary)
    }
    
    private var amountValue: some View {
        Text(TransactionFormatter.formattedAmount(store.transaction.amount))
            .font(.system(.title, design: .monospaced))
            .fontWeight(.bold)
    }
    
    private var addressesSection: some View {
        WithPerceptionTracking {
            VStack(spacing: 15) {
                fromAddressCard
                toAddressCard
            }
        }
    }
    
    private var fromAddressCard: some View {
        detailCard(
            title: "От",
            value: store.transaction.fromAddress,
            onCopy: { store.send(.copyTapped("from")) }
        )
    }
    
    private var toAddressCard: some View {
        detailCard(
            title: "К",
            value: store.transaction.toAddress,
            onCopy: { store.send(.copyTapped("to")) }
        )
    }
    
    private var transactionDetailsSection: some View {
        WithPerceptionTracking {
            VStack(spacing: 15) {
                transactionHashCard
                nonceRow
                gasPriceRow
                gasLimitRow
                networkRow
                dateRow
            }
        }
    }
    
    private var transactionHashCard: some View {
        detailCard(
            title: "Хэш транзакции",
            value: store.transaction.txHash,
            onCopy: { store.send(.copyTapped("hash")) }
        )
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
                detailCardHeader(title: title, value: value, onCopy: onCopy)
                detailCardValue(value)
                detailCardCopyMessage(title: title)
            }
            .padding()
            .background(Color.gray.opacity(0.1))
            .cornerRadius(10)
        }
    }
    
    private func detailCardHeader(title: String, value: String, onCopy: @escaping () -> Void) -> some View {
        HStack {
            detailCardTitle(title)
            Spacer()
            detailCardCopyButton(value: value, onCopy: onCopy)
        }
    }
    
    private func detailCardTitle(_ title: String) -> some View {
        Text(title)
            .font(.headline)
            .foregroundColor(.secondary)
    }
    
    private func detailCardCopyButton(value: String, onCopy: @escaping () -> Void) -> some View {
        Button(action: {
            UIPasteboard.general.string = value
            onCopy()
        }) {
            Image(systemName: "doc.on.doc")
                .foregroundColor(.blue)
        }
    }
    
    private func detailCardValue(_ value: String) -> some View {
        Text(value)
            .font(.system(.body, design: .monospaced))
            .textSelection(.enabled)
    }
    
    @ViewBuilder
    private func detailCardCopyMessage(title: String) -> some View {
        if let copiedField = store.copiedField, copiedField == title.lowercased() {
            CopyMessageView("Скопировано")
        }
    }
    
    private var nonceRow: some View {
        detailRow(title: "Nonce", value: store.transaction.nonce)
    }
    
    private var gasPriceRow: some View {
        detailRow(title: "Gas Price", value: "\(store.transaction.gasPrice) Wei")
    }
    
    private var gasLimitRow: some View {
        detailRow(title: "Gas Limit", value: store.transaction.gasLimit)
    }
    
    private var networkRow: some View {
        detailRow(title: "Сеть", value: store.transaction.network.capitalized)
    }
    
    private var dateRow: some View {
        detailRow(title: "Дата", value: TransactionFormatter.formattedDateLong(store.transaction.date))
    }
    
    private func detailRow(title: String, value: String) -> some View {
        WithPerceptionTracking {
            HStack {
                detailRowTitle(title)
                Spacer()
                detailRowValue(value)
            }
            .padding()
            .background(Color.gray.opacity(0.05))
            .cornerRadius(8)
        }
    }
    
    private func detailRowTitle(_ title: String) -> some View {
        Text(title)
            .font(.headline)
            .foregroundColor(.secondary)
    }
    
    private func detailRowValue(_ value: String) -> some View {
        Text(value)
            .font(.system(.body, design: .monospaced))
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
