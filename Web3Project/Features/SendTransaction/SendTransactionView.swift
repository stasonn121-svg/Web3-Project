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

struct SendTransactionViewWrapper: View {
    @Environment(\.dismiss) var dismiss
    @Environment(\.managedObjectContext) private var viewContext
    
    var body: some View {
        SendTransactionView(
            store: Store(initialState: SendTransactionFeature.State()) {
                SendTransactionFeature()
            } withDependencies: {
                print("🔍 SendTransactionViewWrapper: NSManagedObjectContext: \(Unmanaged.passUnretained(viewContext).toOpaque())")
                $0.transactionService = TransactionService(context: viewContext)
            }
        )
    }
}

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
                    .alert("Транзакция отправлена", isPresented: showSuccessBinding) {
                        Button("OK") {
                            store.send(.dismissSuccess)
                            dismiss()
                        }
                    } message: {
                        successMessage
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
                
                if let errorMessage = store.errorMessage {
                    errorMessageView(errorMessage)
                }
                
                sendButton
            }
        }
    }
    
    private var addressField: some View {
        WithPerceptionTracking {
            VStack(alignment: .leading, spacing: 10) {
                Text("Адрес получателя")
                    .font(.headline)
                    .foregroundColor(.secondary)
                TextField("0x...", text: toAddressBinding)
                    .textFieldStyle(.roundedBorder)
                    .autocapitalization(.none)
                    .autocorrectionDisabled()
                    .font(.system(.body, design: .monospaced))
                    .disabled(store.isLoading)
            }
            .padding(.horizontal)
        }
    }
    
    private var amountField: some View {
        WithPerceptionTracking {
            VStack(alignment: .leading, spacing: 10) {
                Text("Сумма (ETH)")
                    .font(.headline)
                    .foregroundColor(.secondary)
                TextField("0.0", text: amountBinding)
                    .textFieldStyle(.roundedBorder)
                    .keyboardType(.decimalPad)
                    .disabled(store.isLoading)
            }
            .padding(.horizontal)
        }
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
                store.isLoading ? "Отправка..." : "Отправить",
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
    
    private var successMessage: Text {
        if let hash = store.transactionHash {
            return Text("Хэш транзакции: \(hash)")
        } else {
            return Text("Транзакция успешно отправлена")
        }
    }
    
    private var showSuccessBinding: Binding<Bool> {
        Binding(
            get: { store.showSuccess },
            set: { newValue in
                if !newValue {
                    store.send(.dismissSuccess)
                }
            }
        )
    }
    
    private var toAddressBinding: Binding<String> {
        Binding(
            get: { store.toAddress },
            set: { newValue in
                store.send(.toAddressChanged(newValue))
            }
        )
    }
    
    private var amountBinding: Binding<String> {
        Binding(
            get: { store.amount },
            set: { newValue in
                store.send(.amountChanged(newValue))
            }
        )
    }
}

#Preview {
    SendTransactionView(
        store: Store(initialState: SendTransactionFeature.State()) {
            SendTransactionFeature()
        }
    )
}
