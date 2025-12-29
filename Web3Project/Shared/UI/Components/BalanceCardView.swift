//
//  BalanceCardView.swift
//  Web3Project
//
//  Created by Станислав Борисов on 21.12.2025.
//

import SwiftUI

struct BalanceCardView: View {
    let balance: String
    let isLoading: Bool
    let error: String?
    let onRefresh: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("Баланс")
                    .font(.headline)
                    .foregroundColor(.secondary)
                Spacer()
                Button(action: onRefresh) {
                    Image(systemName: "arrow.clockwise")
                        .foregroundColor(.blue)
                        .rotationEffect(.degrees(isLoading ? 360 : 0))
                        .animation(isLoading ? .linear(duration: 1).repeatForever(autoreverses: false) : .default, value: isLoading)
                }
            }
            
            if isLoading {
                HStack {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle())
                    Text("Загрузка...")
                        .font(.system(.body, design: .monospaced))
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding()
                .background(Color.gray.opacity(0.1))
                .cornerRadius(10)
            } else if let error = error {
                Text("Ошибка: \(error)")
                    .font(.system(.body, design: .monospaced))
                    .foregroundColor(.red)
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color.red.opacity(0.1))
                    .cornerRadius(10)
            } else {
                HStack(alignment: .firstTextBaseline, spacing: 5) {
                    Text(balance)
                        .font(.system(.title2, design: .monospaced))
                        .fontWeight(.bold)
                    Text("ETH")
                        .font(.headline)
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding()
                .background(Color.blue.opacity(0.1))
                .cornerRadius(10)
            }
        }
        .padding(.horizontal)
    }
}

#Preview {
    VStack(spacing: 20) {
        BalanceCardView(
            balance: "0.123456",
            isLoading: false,
            error: nil,
            onRefresh: {}
        )
        
        BalanceCardView(
            balance: "",
            isLoading: true,
            error: nil,
            onRefresh: {}
        )
        
        BalanceCardView(
            balance: "",
            isLoading: false,
            error: "Ошибка сети",
            onRefresh: {}
        )
    }
    .padding()
}

