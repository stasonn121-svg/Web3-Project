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
            walletKeysContent
                .padding(.top)
                .navigationTitle("Ключи")
                .navigationBarTitleDisplayMode(.inline)
                .task {
                    store.send(.onAppear)
                }
        }
    }
    
    private var walletKeysContent: some View {
        VStack(spacing: 30) {
            headerIcon
            addressCard
            privateKeyCard
            copyMessageSection
            Spacer()
        }
    }
    
    private var headerIcon: some View {
        IconHeaderView(
            icon: "key.fill",
            title: "Ключи кошелька"
        )
    }
    
    @ViewBuilder
    private var copyMessageSection: some View {
        if !store.copyMessage.isEmpty {
            CopyMessageView(store.copyMessage)
        }
    }
    
    private var addressCard: some View {
        WithPerceptionTracking {
            KeyCardView(
                title: "Адрес кошелька",
                value: store.address,
                onCopy: {
                    store.send(.copyAddressTapped)
                }
            )
        }
    }
    
    private var privateKeyCard: some View {
        WithPerceptionTracking {
            VStack(alignment: .leading, spacing: 10) {
                privateKeyHeader
                privateKeyContent
            }
            .padding(.horizontal)
            .animation(.easeInOut, value: store.showPrivateKey)
        }
    }
    
    private var privateKeyHeader: some View {
        HStack {
            privateKeyTitle
            Spacer()
            copyButton
        }
    }
    
    private var privateKeyTitle: some View {
        Text("Приватный ключ")
            .font(.headline)
            .foregroundColor(.secondary)
    }
    
    @ViewBuilder
    private var copyButton: some View {
        if store.showPrivateKey {
            Button(action: {
                store.send(.copyPrivateKeyTapped)
            }) {
                Image(systemName: "doc.on.doc")
                    .foregroundColor(.blue)
            }
        }
    }
    
    @ViewBuilder
    private var privateKeyContent: some View {
        if store.showPrivateKey {
            privateKeyDisplay
        } else {
            showPrivateKeyButton
        }
    }
    
    private var privateKeyDisplay: some View {
        VStack(alignment: .leading, spacing: 5) {
            privateKeyText
            privateKeyWarning
        }
    }
    
    private var privateKeyText: some View {
        Text(store.privateKey)
            .font(.system(.body, design: .monospaced))
            .padding()
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.red.opacity(0.1))
            .cornerRadius(10)
            .textSelection(.enabled)
    }
    
    private var privateKeyWarning: some View {
        Text("⚠️ Никому не показывайте этот ключ! Он дает полный доступ к вашему кошельку.")
            .font(.caption)
            .foregroundColor(.red)
            .padding(.top, 5)
    }
    
    private var showPrivateKeyButton: some View {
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

#Preview {
    NavigationStack {
        WalletKeysView(
            store: Store(initialState: WalletKeysFeature.State()) {
                WalletKeysFeature()
            }
        )
    }
}

