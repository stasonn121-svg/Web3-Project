//
//  WalletView.swift
//  Web3Project
//
//  Created by Станислав Борисов on 21.12.2025.
//

import SwiftUI
import CoreData
import ComposableArchitecture
import Perception

struct WalletView: View {
    @ComposableArchitecture.Bindable var store: StoreOf<WalletFeature>
    @State private var showCreation = false
    @Environment(\.managedObjectContext) private var viewContext
    
    var body: some View {
        WithPerceptionTracking {
            NavigationStack {
                ScrollView {
                    VStack(spacing: 20) {
                        if store.hasWallet {
                            WalletInfoView(store: store)
                        } else {
                            CreateWalletView(showCreation: $showCreation)
                        }
                    }
                }
                .navigationTitle("Кошелек")
                .navigationBarTitleDisplayMode(.large)
                .sheet(isPresented: $showCreation) {
                    WalletCreationView(
                        store: Store(initialState: WalletCreationFeature.State()) {
                            WalletCreationFeature()
                        }
                    )
                    .onDisappear {
                        store.send(.checkWalletStatus)
                    }
                }
                .onAppear {
                    store.send(.onAppear)
                }
            }
        }
    }
}

struct WalletInfoView: View {
    @ComposableArchitecture.Bindable var store: StoreOf<WalletFeature>
    @Environment(\.managedObjectContext) private var viewContext
    
    var body: some View {
        VStack(spacing: 30) {
            IconHeaderView(
                icon: "wallet.pass.fill",
                title: "Кошелек",
                iconSize: 80
            )
            
            BalanceCardView(
                balance: store.balance,
                isLoading: store.isLoadingBalance,
                error: store.balanceError,
                onRefresh: {
                    store.send(.loadBalance)
                }
            )
            
            KeyCardView(
                title: "Адрес кошелька",
                value: store.walletAddress,
                showCopyButton: false
            )
            
            VStack(spacing: 15) {
                NavigationButton("Отправить ETH", icon: "paperplane.fill", backgroundColor: .blue) {
                    SendTransactionViewWrapper()
                        .environment(\.managedObjectContext, viewContext)
                }
                
                NavigationButton("Показать ключи", icon: "key.fill") {
                    WalletKeysView(
                        store: Store(initialState: WalletKeysFeature.State()) {
                            WalletKeysFeature()
                        }
                    )
                }
            }
            .padding(.horizontal)
            
            Spacer()
        }
        .padding(.top)
    }
}

struct CreateWalletView: View {
    @Binding var showCreation: Bool
    
    var body: some View {
        EmptyStateView(
            icon: "wallet.pass",
            title: "У вас еще нет кошелька",
            description: "Создайте новый Ethereum кошелек для начала работы",
            buttonTitle: "Создать кошелек",
            buttonIcon: "plus.circle.fill",
            onButtonTap: { showCreation = true }
        )
    }
}

#Preview {
    WalletView(
        store: Store(initialState: WalletFeature.State()) {
            WalletFeature()
        }
    )
}

