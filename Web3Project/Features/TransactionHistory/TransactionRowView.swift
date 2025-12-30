//
//  TransactionRowView.swift
//  Web3Project
//
//  Created by Станислав Борисов on 21.12.2025.
//

import SwiftUI
import Foundation

struct TransactionRowView: View {
    let transaction: Transaction
    
    var body: some View {
        transactionRowContent
    }
    
    private var transactionRowContent: some View {
        HStack(spacing: 15) {
            statusIcon
            amountAndDate
            Spacer()
            statusBadge
        }
        .padding(.vertical, 5)
        .contentShape(Rectangle())
    }
    
    private var amountAndDate: some View {
        VStack(alignment: .leading, spacing: 5) {
            toAddressText
            amountText
            dateText
        }
    }
    
    private var toAddressText: some View {
        Text(TransactionFormatter.shortenedAddress(transaction.txHash))
            .font(.headline)
    }
    
    private var amountText: some View {
        Text(TransactionFormatter.formattedAmount(transaction.amount))
            .font(.subheadline)
            .foregroundColor(.secondary)
    }
    
    private var dateText: some View {
        Text(TransactionFormatter.formattedDateShort(transaction.date))
            .font(.caption)
            .foregroundColor(.secondary)
    }
    
    private var statusIcon: some View {
        Image(systemName: statusIconName)
            .font(.title2)
            .foregroundColor(statusColor)
            .frame(width: 40, height: 40)
            .background(statusColor.opacity(0.1))
            .clipShape(Circle())
    }
    
    private var statusIconName: String {
        TransactionStatusStyle.iconName(for: transaction.getStatus())
    }
    
    private var statusColor: Color {
        TransactionStatusStyle.color(for: transaction.getStatus())
    }
    
    private var statusBadge: some View {
        Text(statusText)
            .font(.caption)
            .fontWeight(.medium)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(statusBackgroundColor)
            .foregroundColor(statusTextColor)
            .cornerRadius(8)
    }
    
    private var statusText: String {
        TransactionStatusStyle.text(for: transaction.getStatus())
    }
    
    private var statusBackgroundColor: Color {
        TransactionStatusStyle.backgroundColor(for: transaction.getStatus())
    }
    
    private var statusTextColor: Color {
        TransactionStatusStyle.color(for: transaction.getStatus())
    }
}

