//
//  MainTabView.swift
//  Web3Project
//
//  Created by Станислав Борисов on 21.12.2025.
//

import SwiftUI
import CoreData
import ComposableArchitecture
import Perception

struct MainTabView: View {
    @ComposableArchitecture.Bindable var store: StoreOf<AppFeature>
    @Environment(\.managedObjectContext) private var viewContext
    
    var body: some View {
        WithPerceptionTracking {
            TabView {
            WalletView(store: store.scope(state: \.wallet, action: \.wallet))
                .environment(\.managedObjectContext, viewContext)
                .tabItem {
                    Label("Кошелек", systemImage: "wallet.pass.fill")
                }
            
            TransactionHistoryViewWrapper()
                .environment(\.managedObjectContext, viewContext)
                .tabItem {
                    Label("История", systemImage: "list.bullet.rectangle")
                }
            
            SettingsView(store: store.scope(state: \.settings, action: \.settings))
                .tabItem {
                    Label("Настройки", systemImage: "gearshape.fill")
                }
            }
        }
    }
}

#Preview {
    MainTabView(
        store: Store(initialState: AppFeature.State()) {
            AppFeature()
        }
    )
}

