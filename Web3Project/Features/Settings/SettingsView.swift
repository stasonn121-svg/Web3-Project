//
//  SettingsView.swift
//  Web3Project
//
//  Created by Станислав Борисов on 21.12.2025.
//

import SwiftUI
import ComposableArchitecture
import Perception

struct SettingsView: View {
    @ComposableArchitecture.Bindable var store: StoreOf<SettingsFeature>
    
    var body: some View {
        WithPerceptionTracking {
            NavigationStack {
                settingsList
                    .navigationTitle("Настройки")
                    .navigationBarTitleDisplayMode(.large)
                    .task {
                        store.send(.onAppear)
                    }
            }
        }
    }
    
    private var settingsList: some View {
        List {
            walletSection
            aboutSection
        }
    }
    
    private var walletSection: some View {
        Section("Кошелек") {
            walletStatusView
        }
    }
    
    @ViewBuilder
    private var walletStatusView: some View {
        if store.hasWallet {
            walletCreatedView
        } else {
            walletNotCreatedView
        }
    }
    
    private var walletCreatedView: some View {
        Group {
            walletStatusRow(icon: "checkmark.circle.fill", color: .green, text: "Кошелек создан")
            
            NavigationLink {
                WalletKeysView(
                    store: Store(initialState: WalletKeysFeature.State()) {
                        WalletKeysFeature()
                    }
                )
            } label: {
                HStack {
                    Image(systemName: "key.fill")
                    Text("Просмотр ключей")
                }
            }
            
            Button(action: {
                store.send(.deleteWalletTapped)
            }) {
                HStack {
                    Image(systemName: "trash.fill")
                        .foregroundColor(.red)
                    Text("Удалить кошелек")
                        .foregroundColor(.red)
                }
            }
        }
    }
    
    private var walletNotCreatedView: some View {
        walletStatusRow(icon: "xmark.circle.fill", color: .red, text: "Кошелек не создан")
    }
    
    private func walletStatusRow(icon: String, color: Color, text: String) -> some View {
        HStack {
            Image(systemName: icon)
                .foregroundColor(color)
            Text(text)
        }
    }
    
    private var aboutSection: some View {
        Section("О приложении") {
            aboutRow(title: "Версия", value: "1.0.0")
            aboutRow(title: "Тема", value: "Web3")
        }
    }
    
    private func aboutRow(title: String, value: String) -> some View {
        HStack {
            Text(title)
            Spacer()
            Text(value)
                .foregroundColor(.secondary)
        }
    }
}

#Preview {
    SettingsView(
        store: Store(initialState: SettingsFeature.State()) {
            SettingsFeature()
        }
    )
}

