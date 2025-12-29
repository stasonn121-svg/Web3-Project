//
//  TransactionHistoryView.swift
//  Web3Project
//
//  Created by Станислав Борисов on 21.12.2025.
//

import SwiftUI
import CoreData
import ComposableArchitecture
import Perception

struct TransactionHistoryViewWrapper: View {
    @Environment(\.managedObjectContext) private var viewContext
    @State private var store: StoreOf<TransactionHistoryFeature>?
    
    var body: some View {
        Group {
            if let store = store {
                TransactionHistoryView(store: store)
            } else {
                ProgressView("Загрузка...")
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .task(id: Unmanaged.passUnretained(viewContext).toOpaque()) {
            // Создаем Store заново при изменении viewContext
            print("🔍 TransactionHistoryViewWrapper: Создаем/обновляем Store для TransactionHistoryFeature")
            print("🔍 TransactionHistoryViewWrapper: NSManagedObjectContext: \(Unmanaged.passUnretained(viewContext).toOpaque())")
            store = Store(initialState: TransactionHistoryFeature.State()) {
                TransactionHistoryFeature()
            } withDependencies: {
                print("🔍 TransactionHistoryViewWrapper: Устанавливаем TransactionService с NSManagedObjectContext: \(Unmanaged.passUnretained(viewContext).toOpaque())")
                $0.transactionService = TransactionService(context: viewContext)
            }
            // Загружаем транзакции сразу после создания Store
            print("🔄 TransactionHistoryViewWrapper: Отправляем onAppear для загрузки транзакций")
            store?.send(.onAppear)
        }
    }
}

struct TransactionHistoryView: View {
    @ComposableArchitecture.Bindable var store: StoreOf<TransactionHistoryFeature>
    
    var body: some View {
        WithPerceptionTracking {
            NavigationStack {
                contentView
                    .navigationTitle("История транзакций")
                    .navigationBarTitleDisplayMode(.large)
                    .onAppear {
                        // Обновляем список транзакций при появлении view
                        // Это гарантирует, что новые транзакции будут отображаться
                        print("👁️ TransactionHistoryView появился на экране")
                        store.send(.onAppear)
                    }
                    .task {
                        // Дополнительно обновляем список при появлении view
                        // Это гарантирует актуальность данных
                        print("🔄 Загружаем транзакции через task")
                        store.send(.loadTransactions)
                    }
            }
        }
    }
    
    @ViewBuilder
    private var contentView: some View {
        WithPerceptionTracking {
            VStack {
                if store.isLoading {
                    ProgressView("Загрузка...")
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if store.transactions.isEmpty {
                    VStack {
                        emptyStateView
                        // Отладочная информация
                        Text("Отладка: transactions.count = \(store.transactions.count)")
                            .font(.caption)
                            .foregroundColor(.red)
                            .padding()
                    }
                } else {
                    transactionsList
                }
            }
           
        }
    }
    
    private var emptyStateView: some View {
        VStack(spacing: 20) {
            Image(systemName: "list.bullet.rectangle")
                .font(.system(size: 60))
                .foregroundColor(.gray)
            
            Text("Нет транзакций")
                .font(.title2)
                .fontWeight(.semibold)
            
            Text("История ваших транзакций появится здесь")
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    private var transactionsList: some View {
        WithPerceptionTracking {
            List {
                ForEach(store.transactions) { transaction in
                    TransactionRowView(transaction: transaction)
                        .onTapGesture {
                            store.send(.transactionTapped(transaction))
                        }
                }
            }
            .navigationDestination(item: selectedTransactionBinding) { transaction in
                TransactionDetailView(
                    store: Store(initialState: TransactionDetailFeature.State(transaction: transaction)) {
                        TransactionDetailFeature()
                    }
                )
            }
            .refreshable {
                store.send(.loadTransactions)
            }
        }
    }
    
    private var selectedTransactionBinding: Binding<Transaction?> {
        Binding(
            get: { store.selectedTransaction },
            set: { newValue in
                if newValue == nil {
                    store.send(.transactionDeselected)
                }
            }
        )
    }
}

struct TransactionRowView: View {
    let transaction: Transaction
    
    var body: some View {
        HStack(spacing: 15) {
            // Иконка статуса
            statusIcon
            
            VStack(alignment: .leading, spacing: 5) {
                // Адрес получателя (сокращенный)
                Text(shortenedAddress(transaction.toAddress))
                    .font(.headline)
                
                // Сумма
                Text("\(transaction.amount) ETH")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                
                // Дата
                Text(formattedDate(transaction.date))
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            // Статус
            statusBadge
        }
        .padding(.vertical, 5)
    }
    
    private var statusIcon: some View {
        Image(systemName: iconName)
            .font(.title2)
            .foregroundColor(iconColor)
            .frame(width: 40, height: 40)
            .background(iconColor.opacity(0.1))
            .clipShape(Circle())
    }
    
    private var iconName: String {
        switch transaction.getStatus() {
        case .pending:
            return "clock.fill"
        case .confirmed:
            return "checkmark.circle.fill"
        case .failed:
            return "xmark.circle.fill"
        }
    }
    
    private var iconColor: Color {
        switch transaction.getStatus() {
        case .pending:
            return .orange
        case .confirmed:
            return .green
        case .failed:
            return .red
        }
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
        switch transaction.getStatus() {
        case .pending:
            return "Ожидание"
        case .confirmed:
            return "Подтверждена"
        case .failed:
            return "Ошибка"
        }
    }
    
    private var statusBackgroundColor: Color {
        switch transaction.getStatus() {
        case .pending:
            return .orange.opacity(0.2)
        case .confirmed:
            return .green.opacity(0.2)
        case .failed:
            return .red.opacity(0.2)
        }
    }
    
    private var statusTextColor: Color {
        switch transaction.getStatus() {
        case .pending:
            return .orange
        case .confirmed:
            return .green
        case .failed:
            return .red
        }
    }
    
    private func shortenedAddress(_ address: String) -> String {
        guard address.count > 10 else { return address }
        let prefix = String(address.prefix(6))
        let suffix = String(address.suffix(4))
        return "\(prefix)...\(suffix)"
    }
    
    private func formattedDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .short
        formatter.timeStyle = .short
        formatter.locale = Locale(identifier: "ru_RU")
        return formatter.string(from: date)
    }
}

#Preview {
    TransactionHistoryView(
        store: Store(initialState: TransactionHistoryFeature.State()) {
            TransactionHistoryFeature()
        }
    )
}
