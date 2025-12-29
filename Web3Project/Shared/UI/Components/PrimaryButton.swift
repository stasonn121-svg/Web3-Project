//
//  PrimaryButton.swift
//  Web3Project
//
//  Created by Станислав Борисов on 21.12.2025.
//

import SwiftUI

struct PrimaryButton: View {
    let title: String
    let icon: String?
    let action: () -> Void
    var isLoading: Bool = false
    var backgroundColor: Color = .blue
    var foregroundColor: Color = .white
    
    init(
        _ title: String,
        icon: String? = nil,
        isLoading: Bool = false,
        backgroundColor: Color = .blue,
        foregroundColor: Color = .white,
        action: @escaping () -> Void
    ) {
        self.title = title
        self.icon = icon
        self.isLoading = isLoading
        self.backgroundColor = backgroundColor
        self.foregroundColor = foregroundColor
        self.action = action
    }
    
    var body: some View {
        Button(action: action) {
            HStack {
                if isLoading {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: foregroundColor))
                } else {
                    if let icon = icon {
                        Image(systemName: icon)
                    }
                    Text(title)
                }
            }
            .font(.headline)
            .foregroundColor(foregroundColor)
            .frame(maxWidth: .infinity)
            .padding()
            .background(backgroundColor)
            .cornerRadius(10)
        }
        .disabled(isLoading)
    }
}

#Preview {
    VStack(spacing: 20) {
        PrimaryButton("Создать кошелек", icon: "plus.circle.fill") {}
        PrimaryButton("Продолжить", isLoading: true) {}
        PrimaryButton("Удалить", icon: "trash.fill", backgroundColor: .red) {}
    }
    .padding()
}

