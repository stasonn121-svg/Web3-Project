//
//  WalletCreationView.swift
//  Web3Project
//
//  Created by Станислав Борисов on 21.12.2025.
//

import SwiftUI
import ComposableArchitecture
import Perception

struct WalletCreationView: View {
    @ComposableArchitecture.Bindable var store: StoreOf<WalletCreationFeature>
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        WithPerceptionTracking {
            NavigationStack {
                VStack(spacing: 30) {
                    if !store.showMnemonic && !store.walletCreated {
                        WalletCreationStartView(store: store)
                    } else if store.showMnemonic && !store.walletCreated {
                        WalletCreationMnemonicView(store: store)
                    } else if store.walletCreated {
                        SuccessView(
                            title: "Кошелек создан!",
                            message: "Ваш кошелек успешно создан и готов к использованию",
                            buttonTitle: "Готово",
                            onButtonTap: { dismiss() }
                        )
                    }
                    
                    Spacer()
                }
                .navigationTitle("Создание кошелька")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    if !store.walletCreated {
                        ToolbarItem(placement: .navigationBarLeading) {
                            Button("Отмена") {
                                dismiss()
                            }
                        }
                    }
                }
            }
        }
    }
}

#Preview {
    WalletCreationView(
        store: Store(initialState: WalletCreationFeature.State()) {
            WalletCreationFeature()
        }
    )
}

