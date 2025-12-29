//
//  EmptyStateView.swift
//  Web3Project
//
//  Created by Станислав Борисов on 21.12.2025.
//

import SwiftUI

struct EmptyStateView: View {
    let icon: String
    let title: String
    let description: String
    let buttonTitle: String
    let buttonIcon: String?
    let onButtonTap: () -> Void
    
    init(
        icon: String,
        title: String,
        description: String,
        buttonTitle: String,
        buttonIcon: String? = nil,
        onButtonTap: @escaping () -> Void
    ) {
        self.icon = icon
        self.title = title
        self.description = description
        self.buttonTitle = buttonTitle
        self.buttonIcon = buttonIcon
        self.onButtonTap = onButtonTap
    }
    
    var body: some View {
        VStack(spacing: 30) {
            Image(systemName: icon)
                .font(.system(size: 80))
                .foregroundColor(.gray)
            
            Text(title)
                .font(.title2)
                .fontWeight(.semibold)
            
            Text(description)
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            
            PrimaryButton(buttonTitle, icon: buttonIcon, action: onButtonTap)
                .padding(.horizontal)
            
            Spacer()
        }
        .padding(.top, 50)
    }
}

#Preview {
    EmptyStateView(
        icon: "wallet.pass",
        title: "У вас еще нет кошелька",
        description: "Создайте новый Ethereum кошелек для начала работы",
        buttonTitle: "Создать кошелек",
        buttonIcon: "plus.circle.fill",
        onButtonTap: {}
    )
}

