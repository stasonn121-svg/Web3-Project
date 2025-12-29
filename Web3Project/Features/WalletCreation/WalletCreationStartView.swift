//
//  WalletCreationStartView.swift
//  Web3Project
//
//  Created by Станислав Борисов on 21.12.2025.
//

import SwiftUI
import ComposableArchitecture
import Perception

struct WalletCreationStartView: View {
    @ComposableArchitecture.Bindable var store: StoreOf<WalletCreationFeature>
    
    var body: some View {
        WithPerceptionTracking {
            VStack(spacing: 20) {
                IconHeaderView(
                    icon: "shield.checkered",
                    title: "Создание кошелька",
                    iconSize: 60
                )
                
                Text("Ваша seed фраза будет показана один раз. Обязательно сохраните её в безопасном месте!")
                    .font(.body)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
                
                PrimaryButton(
                    "Продолжить",
                    isLoading: store.isLoading,
                    action: {
                        store.send(.generateMnemonicTapped)
                    }
                )
                .padding(.horizontal)
            }
            .padding(.top, 50)
        }
    }
}

#Preview {
    WalletCreationStartView(
        store: Store(initialState: WalletCreationFeature.State()) {
            WalletCreationFeature()
        }
    )
}

