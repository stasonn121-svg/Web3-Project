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
import Foundation

struct TransactionHistoryView: View {
    @ComposableArchitecture.Bindable var store: StoreOf<TransactionHistoryFeature>
    
    var body: some View {
        WithPerceptionTracking {
            NavigationStack {
                contentView
                    .navigationTitle("История транзакций")
                    .navigationBarTitleDisplayMode(.large)
            }
        }
    }
    
    @ViewBuilder
    private var contentView: some View {
        WithPerceptionTracking {
            if store.isLoading {
                loadingView
            } else if store.transactions.isEmpty {
                emptyStateView
            } else {
                transactionsList
            }
        }
    }
    
    private var loadingView: some View {
        ProgressView("Загрузка...")
            .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    private var emptyStateView: some View {
        VStack(spacing: 20) {
            emptyStateIcon
            emptyStateTitle
            emptyStateDescription
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    private var emptyStateIcon: some View {
        Image(systemName: "list.bullet.rectangle")
            .font(.system(size: 60))
            .foregroundColor(.gray)
    }
    
    private var emptyStateTitle: some View {
        Text("Нет транзакций")
            .font(.title2)
            .fontWeight(.semibold)
    }
    
    private var emptyStateDescription: some View {
        Text("История ваших транзакций появится здесь")
            .font(.body)
            .foregroundColor(.secondary)
            .multilineTextAlignment(.center)
            .padding(.horizontal)
    }
    
    private var transactionsList: some View {
        WithPerceptionTracking {
            transactionsListContent
                .listStyle(.plain)
                .navigationDestination(item: navigationDestinationBinding) { transaction in
                    transactionDetailView(for: transaction)
                }
                .refreshable {
                    store.send(.loadTransactions)
                }
        }
    }
    
    private var transactionsListContent: some View {
        List {
            ForEach(store.transactions) { transaction in
                transactionRow(transaction)
            }
        }
    }
    
    private func transactionRow(_ transaction: Transaction) -> some View {
        TransactionRowView(transaction: transaction)
            .onTapGesture {
                store.send(.transactionTapped(transaction))
            }
            .listRowInsets(EdgeInsets())
            .listRowSeparator(.hidden)
            .padding(.horizontal, 20)
            .padding(.bottom, 8)
    }
    
    private var navigationDestinationBinding: Binding<Transaction?> {
        Binding(
            get: { store.selectedTransaction },
            set: { newValue in
                if newValue == nil {
                    store.send(.transactionDeselected)
                }
            }
        )
    }
    
    private func transactionDetailView(for transaction: Transaction) -> some View {
        TransactionDetailView(
            store: Store(initialState: TransactionDetailFeature.State(transaction: transaction)) {
                TransactionDetailFeature()
            }
        )
    }
}

#Preview {
    TransactionHistoryView(
        store: Store(initialState: TransactionHistoryFeature.State()) {
            TransactionHistoryFeature()
        }
    )
}
