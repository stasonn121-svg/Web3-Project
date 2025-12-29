//
//  SuccessView.swift
//  Web3Project
//
//  Created by Станислав Борисов on 21.12.2025.
//

import SwiftUI

struct SuccessView: View {
    let title: String
    let message: String
    let buttonTitle: String
    let onButtonTap: () -> Void
    
    var body: some View {
        VStack(spacing: 30) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 80))
                .foregroundColor(.green)
            
            Text(title)
                .font(.title)
                .fontWeight(.bold)
            
            Text(message)
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            
            PrimaryButton(buttonTitle, action: onButtonTap)
                .padding(.horizontal)
        }
        .padding(.top, 50)
    }
}

#Preview {
    SuccessView(
        title: "Кошелек создан!",
        message: "Ваш кошелек успешно создан и готов к использованию",
        buttonTitle: "Готово",
        onButtonTap: {}
    )
}

