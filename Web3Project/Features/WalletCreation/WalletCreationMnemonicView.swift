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
            VStack(spacing: 20) {
                Text("Ваша seed фраза")
                    .font(.title2)
                    .fontWeight(.bold)
                
                Text("Запишите эти 12 слов в безопасном месте. Эта фраза будет показана только один раз!")
                    .font(.caption)
                    .foregroundColor(.red)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
                
                MnemonicGridView(words: store.mnemonic)
                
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
            .padding(.top)
        }
    }
}
