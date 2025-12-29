//
//  WalletKeysView.swift
//  Web3Project
//
//  Created by Станислав Борисов on 21.12.2025.
//

import SwiftUI
import ComposableArchitecture
import Perception

struct WalletKeysView: View {
    @ComposableArchitecture.Bindable var store: StoreOf<WalletKeysFeature>
    
    var body: some View {
        WithPerceptionTracking {
            VStack(spacing: 30) {
                IconHeaderView(
                    icon: "key.fill",
                    title: "Ключи кошелька"
                )
                
                addressCard
                
                privateKeyCard
                
                if !store.copyMessage.isEmpty {
                    CopyMessageView(store.copyMessage)
                }
                
                Spacer()
            }
            .padding(.top)
            .navigationTitle("Ключи")
            .navigationBarTitleDisplayMode(.inline)
            .onAppear {
                store.send(.onAppear)
            }
        }
    }
    
    private var addressCard: some View {
        KeyCardView(
            title: "Адрес кошелька",
            value: store.address,
            onCopy: {
                store.send(.copyAddressTapped)
            }
        )
    }
    
    private var privateKeyCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("Приватный ключ")
                    .font(.headline)
                    .foregroundColor(.secondary)
                Spacer()
                if store.showPrivateKey {
                    Button(action: {
                        store.send(.copyPrivateKeyTapped)
                    }) {
                        Image(systemName: "doc.on.doc")
                            .foregroundColor(.blue)
                    }
                }
            }
            
            if store.showPrivateKey {
                Text(store.privateKey)
                    .font(.system(.body, design: .monospaced))
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color.red.opacity(0.1))
                    .cornerRadius(10)
                    .textSelection(.enabled)
                
                Text("⚠️ Никому не показывайте этот ключ! Он дает полный доступ к вашему кошельку.")
                    .font(.caption)
                    .foregroundColor(.red)
                    .padding(.top, 5)
            } else {
                PrimaryButton(
                    "Показать приватный ключ",
                    icon: "eye.fill",
                    backgroundColor: .red,
                    action: {
                        store.send(.showPrivateKeyTapped)
                    }
                )
            }
        }
        .padding(.horizontal)
        .animation(.easeInOut, value: store.showPrivateKey)
    }
    
}

#Preview {
    NavigationStack {
        WalletKeysView(
            store: Store(initialState: WalletKeysFeature.State()) {
                WalletKeysFeature()
            }
        )
    }
}

