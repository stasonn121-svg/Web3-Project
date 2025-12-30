//
//  SendTransactionView.swift
//  Web3Project
//
//  Created by Станислав Борисов on 21.12.2025.
//

import SwiftUI
import CoreData
import ComposableArchitecture
import Perception

struct SendTransactionView: View {
    @ComposableArchitecture.Bindable var store: StoreOf<SendTransactionFeature>
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        WithPerceptionTracking {
            NavigationStack {
                contentView
                    .padding(.top)
                    .navigationTitle("Отправить")
                    .navigationBarTitleDisplayMode(.inline)
                    .toolbar {
                        ToolbarItem(placement: .navigationBarLeading) {
                            Button("Отмена") {
                                dismiss()
                            }
                        }
                    }
                    .alert("Транзакция отправлена", isPresented: successAlertBinding) {
                        successAlertButton
                    } message: {
                        successAlertMessage
                    }
            }
        }
    }
    
    @ViewBuilder
    private var contentView: some View {
        WithPerceptionTracking {
            ScrollView {
                VStack(spacing: 25) {
                    headerView
                    formView
                }
                .padding()
            }
        }
    }
    
    private var headerView: some View {
        WithPerceptionTracking {
            IconHeaderView(
                icon: "paperplane.fill",
                title: "Отправить ETH",
                iconSize: 60
            )
        }
    }
    
    private var formView: some View {
        WithPerceptionTracking {
            VStack(spacing: 20) {
                addressField
                amountField
                errorMessageSection
                sendButton
            }
        }
    }
    
    @ViewBuilder
    private var errorMessageSection: some View {
        if let errorMessage = store.errorMessage {
            errorMessageView(errorMessage)
        }
    }
    
    private var addressField: some View {
        WithPerceptionTracking {
            VStack(alignment: .leading, spacing: 10) {
                addressFieldTitle
                addressFieldInput
            }
            .padding(.horizontal)
        }
    }
    
    private var addressFieldTitle: some View {
        Text("Адрес получателя")
            .font(.headline)
            .foregroundColor(.secondary)
    }
    
    private var addressFieldInput: some View {
        TextField("0x...", text: Binding(
            get: { store.toAddress },
            set: { newValue in
                store.send(.toAddressChanged(newValue))
            }
        ))
        .textFieldStyle(.roundedBorder)
        .autocapitalization(.none)
        .autocorrectionDisabled()
        .font(.system(.body, design: .monospaced))
        .disabled(store.isLoading)
    }
    
    private var amountField: some View {
        WithPerceptionTracking {
            VStack(alignment: .leading, spacing: 10) {
                amountFieldTitle
                amountFieldInput
            }
            .padding(.horizontal)
        }
    }
    
    private var amountFieldTitle: some View {
        Text("Сумма (ETH)")
            .font(.headline)
            .foregroundColor(.secondary)
    }
    
    private var amountFieldInput: some View {
        TextField("0.0", text: Binding(
            get: { store.amount },
            set: { newValue in
                store.send(.amountChanged(newValue))
            }
        ))
        .textFieldStyle(.roundedBorder)
        .keyboardType(.decimalPad)
        .disabled(store.isLoading)
    }
    
    private func errorMessageView(_ message: String) -> some View {
        Text(message)
            .font(.caption)
            .foregroundColor(.red)
            .padding(.horizontal)
    }
    
    private var sendButton: some View {
        WithPerceptionTracking {
            PrimaryButton(
                sendButtonTitle,
                icon: "paperplane.fill",
                isLoading: store.isLoading,
                backgroundColor: .blue,
                action: {
                    store.send(.sendTapped)
                }
            )
            .padding(.horizontal)
            .disabled(store.isLoading)
        }
    }
    
    private var sendButtonTitle: String {
        store.isLoading ? "Отправка..." : "Отправить"
    }
    
    private var successAlertBinding: Binding<Bool> {
        Binding(
            get: { store.showSuccess },
            set: { newValue in
                if !newValue {
                    store.send(.dismissSuccess)
                }
            }
        )
    }
    
    private var successAlertButton: some View {
        Button("OK") {
            store.send(.dismissSuccess)
            dismiss()
        }
    }
    
    @ViewBuilder
    private var successAlertMessage: some View {
        if let hash = store.transactionHash {
            Text("Хэш транзакции: \(hash)")
        } else {
            Text("Транзакция успешно отправлена")
        }
    }
    
}

#Preview {
    SendTransactionView(
        store: Store(initialState: SendTransactionFeature.State()) {
            SendTransactionFeature()
        }
    )
}
