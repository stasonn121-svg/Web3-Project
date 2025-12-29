//
//  NavigationButton.swift
//  Web3Project
//
//  Created by Станислав Борисов on 21.12.2025.
//

import SwiftUI

struct NavigationButton<Destination: View>: View {
    let title: String
    let icon: String
    let backgroundColor: Color
    let destination: () -> Destination
    
    init(
        _ title: String,
        icon: String,
        backgroundColor: Color = .blue,
        @ViewBuilder destination: @escaping () -> Destination
    ) {
        self.title = title
        self.icon = icon
        self.backgroundColor = backgroundColor
        self.destination = destination
    }
    
    var body: some View {
        NavigationLink(destination: destination()) {
            HStack {
                Image(systemName: icon)
                Text(title)
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(backgroundColor)
            .foregroundColor(.white)
            .cornerRadius(10)
        }
    }
}

#Preview {
    NavigationStack {
        VStack(spacing: 15) {
            NavigationButton("Показать ключи", icon: "key.fill") {
                Text("Keys View")
            }
            
            NavigationButton("Тестовый экран", icon: "arrow.right.circle.fill", backgroundColor: .green) {
                Text("Test View")
            }
        }
        .padding()
    }
}

