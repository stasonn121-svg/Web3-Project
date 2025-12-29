//
//  IconHeaderView.swift
//  Web3Project
//
//  Created by Станислав Борисов on 21.12.2025.
//

import SwiftUI

struct IconHeaderView: View {
    let icon: String
    let title: String
    let iconSize: CGFloat
    let iconColor: Color
    
    init(
        icon: String,
        title: String,
        iconSize: CGFloat = 60,
        iconColor: Color = .blue
    ) {
        self.icon = icon
        self.title = title
        self.iconSize = iconSize
        self.iconColor = iconColor
    }
    
    var body: some View {
        VStack(spacing: 15) {
            Image(systemName: icon)
                .font(.system(size: iconSize))
                .foregroundColor(iconColor)
            
            Text(title)
                .font(.title)
                .fontWeight(.bold)
        }
    }
}

#Preview {
    VStack(spacing: 30) {
        IconHeaderView(icon: "wallet.pass.fill", title: "Кошелек")
        IconHeaderView(icon: "key.fill", title: "Ключи", iconColor: .blue)
        IconHeaderView(icon: "shield.checkered", title: "Безопасность", iconColor: .green)
    }
}

