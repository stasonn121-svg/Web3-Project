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
            walletCreationStartContent
        }
    }
    
    private var walletCreationStartContent: some View {
        VStack(spacing: 20) {
            headerIcon
            descriptionText
            continueButton
        }
        .padding(.top, 50)
    }
    
    private var headerIcon: some View {
        IconHeaderView(
            icon: "shield.checkered",
            title: "Создание кошелька",
            iconSize: 60
        )
    }
    
    private var descriptionText: some View {
        Text("Ваша seed фраза будет показана один раз. Обязательно сохраните её в безопасном месте!")
            .font(.body)
            .foregroundColor(.secondary)
            .multilineTextAlignment(.center)
            .padding(.horizontal)
    }
    
    private var continueButton: some View {
        PrimaryButton(
            "Продолжить",
            isLoading: store.isLoading,
            action: {
                store.send(.generateMnemonicTapped)
            }
        )
        .padding(.horizontal)
    }
}

#Preview {
    WalletCreationStartView(
        store: Store(initialState: WalletCreationFeature.State()) {
            WalletCreationFeature()
        }
    )
}

