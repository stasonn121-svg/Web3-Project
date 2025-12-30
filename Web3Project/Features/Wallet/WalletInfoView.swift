//
//  WalletInfoView.swift
//  Web3Project
//
//  Created by Станислав Борисов on 21.12.2025.
//

import SwiftUI
import CoreData
import ComposableArchitecture
import Perception

struct WalletInfoView: View {
    @ComposableArchitecture.Bindable var store: StoreOf<WalletFeature>
    @Environment(\.managedObjectContext) private var viewContext
    
    var body: some View {
        WithPerceptionTracking {
            walletInfoContent
        }
    }
    
    private var walletInfoContent: some View {
        VStack(spacing: 30) {
            headerIcon
            balanceCard
            addressCard
            actionButtons
            Spacer()
        }
        .padding(.top)
    }
    
    private var headerIcon: some View {
        IconHeaderView(
            icon: "wallet.pass.fill",
            title: "Кошелек",
            iconSize: 80
        )
    }
    
    private var balanceCard: some View {
        BalanceCardView(
            balance: store.balance,
            isLoading: store.isLoadingBalance,
            error: store.balanceError,
            onRefresh: {
                store.send(.loadBalance)
            }
        )
    }
    
    private var addressCard: some View {
        KeyCardView(
            title: "Адрес кошелька",
            value: store.walletAddress,
            showCopyButton: false
        )
    }
    
    private var actionButtons: some View {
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
    }
}

