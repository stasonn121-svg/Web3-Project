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
                List {
                Section("Кошелек") {
                    if store.hasWallet {
                        HStack {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundColor(.green)
                            Text("Кошелек создан")
                        }
                        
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
                    } else {
                        HStack {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundColor(.red)
                            Text("Кошелек не создан")
                        }
                    }
                }
                
                Section("О приложении") {
                    HStack {
                        Text("Версия")
                        Spacer()
                        Text("1.0.0")
                            .foregroundColor(.secondary)
                    }
                    
                    HStack {
                        Text("Тема")
                        Spacer()
                        Text("Web3")
                            .foregroundColor(.secondary)
                    }
                }
            }
            .navigationTitle("Настройки")
            .navigationBarTitleDisplayMode(.large)
                .onAppear {
                    store.send(.onAppear)
                }
            }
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

