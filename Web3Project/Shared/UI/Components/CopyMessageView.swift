//
//  CopyMessageView.swift
//  Web3Project
//
//  Created by Станислав Борисов on 21.12.2025.
//

import SwiftUI

struct CopyMessageView: View {
    let message: String
    let color: Color
    
    init(_ message: String, color: Color = .green) {
        self.message = message
        self.color = color
    }
    
    var body: some View {
        Text(message)
            .font(.caption)
            .foregroundColor(color)
            .padding()
            .background(color.opacity(0.1))
            .cornerRadius(8)
            .padding(.horizontal)
    }
}

#Preview {
    VStack {
        CopyMessageView("Приватный ключ скопирован")
        CopyMessageView("Ошибка копирования", color: .red)
    }
}

