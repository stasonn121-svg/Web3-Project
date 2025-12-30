//
//  WalletCreationMnemonicView.swift
//  Web3Project
//
//  Created by Станислав Борисов on 21.12.2025.
//

import SwiftUI
import ComposableArchitecture
import Perception

struct WalletCreationMnemonicView: View {
    @ComposableArchitecture.Bindable var store: StoreOf<WalletCreationFeature>
    
    var body: some View {
        WithPerceptionTracking {
            walletCreationMnemonicContent
        }
    }
    
    private var walletCreationMnemonicContent: some View {
        VStack(spacing: 20) {
            titleText
            warningText
            mnemonicGrid
            confirmButton
        }
        .padding(.top)
    }
    
    private var titleText: some View {
        Text("Ваша seed фраза")
            .font(.title2)
            .fontWeight(.bold)
    }
    
    private var warningText: some View {
        Text("Запишите эти 12 слов в безопасном месте. Эта фраза будет показана только один раз!")
            .font(.caption)
            .foregroundColor(.red)
            .multilineTextAlignment(.center)
            .padding(.horizontal)
    }
    
    private var mnemonicGrid: some View {
        MnemonicGridView(words: store.mnemonic)
    }
    
    private var confirmButton: some View {
        PrimaryButton(
            "Я сохранил фразу",
            isLoading: store.isLoading,
            backgroundColor: .green,
            action: {
                store.send(.confirmMnemonicTapped)
            }
        )
        .padding(.horizontal)
    }
}
