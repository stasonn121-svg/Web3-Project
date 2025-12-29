//
//  KeyCardView.swift
//  Web3Project
//
//  Created by Станислав Борисов on 21.12.2025.
//

import SwiftUI

struct KeyCardView: View {
    let title: String
    let value: String
    let showCopyButton: Bool
    let backgroundColor: Color
    let onCopy: (() -> Void)?
    
    init(
        title: String,
        value: String,
        showCopyButton: Bool = true,
        backgroundColor: Color = .gray.opacity(0.1),
        onCopy: (() -> Void)? = nil
    ) {
        self.title = title
        self.value = value
        self.showCopyButton = showCopyButton
        self.backgroundColor = backgroundColor
        self.onCopy = onCopy
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text(title)
                    .font(.headline)
                    .foregroundColor(.secondary)
                Spacer()
                if showCopyButton, let onCopy = onCopy {
                    Button(action: onCopy) {
                        Image(systemName: "doc.on.doc")
                            .foregroundColor(.blue)
                    }
                }
            }
            
            Text(value)
                .font(.system(.body, design: .monospaced))
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(backgroundColor)
                .cornerRadius(10)
                .textSelection(.enabled)
        }
        .padding(.horizontal)
    }
}

#Preview {
    VStack(spacing: 20) {
        KeyCardView(
            title: "Адрес кошелька",
            value: "0x1234567890abcdef1234567890abcdef12345678",
            onCopy: {}
        )
        
        KeyCardView(
            title: "Приватный ключ",
            value: "0xabcdef1234567890abcdef1234567890abcdef12",
            backgroundColor: .red.opacity(0.1),
            onCopy: {}
        )
    }
    .padding()
}

