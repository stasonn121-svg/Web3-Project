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
                scrollView
                    .navigationTitle("Кошелек")
                    .navigationBarTitleDisplayMode(.large)
                    .sheet(isPresented: $showCreation) {
                        createView
                    }
                    .onAppear {
                        store.send(.onAppear)
                    }
            }
        }
    }
    
    private var scrollView: some View {
        ScrollView {
            VStack(spacing: 20) {
                if store.hasWallet {
                    WalletInfoView(store: store)
                } else {
                    CreateWalletView(showCreation: $showCreation)
                }
            }
        }
    }
    
    private var createView: some View {
        WalletCreationView(
            store: Store(initialState: WalletCreationFeature.State()) {
                WalletCreationFeature()
            }
        ).onDisappear {
            store.send(.checkWalletStatus)
        }
    }
}

#Preview {
    WalletView(
        store: Store(initialState: WalletFeature.State()) {
            WalletFeature()
        }
    )
}

