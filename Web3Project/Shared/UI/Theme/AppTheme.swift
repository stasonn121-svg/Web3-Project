//
//  AppTheme.swift
//  Web3Project
//
//  Created by Станислав Борисов on 21.12.2025.
//

import SwiftUI

struct AppTheme {
    // Цвета
    struct Colors {
        static let primary = Color.blue
        static let secondary = Color.gray
        static let success = Color.green
        static let danger = Color.red
        static let warning = Color.orange
        
        // Фоновые цвета
        static let background = Color(.systemBackground)
        static let secondaryBackground = Color.gray.opacity(0.1)
        static let cardBackground = Color.gray.opacity(0.1)
        static let dangerBackground = Color.red.opacity(0.1)
    }
    
    // Размеры
    struct Spacing {
        static let small: CGFloat = 8
        static let medium: CGFloat = 16
        static let large: CGFloat = 24
        static let extraLarge: CGFloat = 32
    }
    
    // Радиусы скругления
    struct CornerRadius {
        static let small: CGFloat = 8
        static let medium: CGFloat = 10
        static let large: CGFloat = 16
    }
    
    // Размеры иконок
    struct IconSize {
        static let small: CGFloat = 20
        static let medium: CGFloat = 40
        static let large: CGFloat = 60
        static let extraLarge: CGFloat = 80
    }
}

// Модификаторы для переиспользования
extension View {
    func cardStyle(backgroundColor: Color = AppTheme.Colors.cardBackground) -> some View {
        self
            .padding()
            .background(backgroundColor)
            .cornerRadius(AppTheme.CornerRadius.medium)
    }
    
    func primaryButtonStyle() -> some View {
        self
            .font(.headline)
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding()
            .background(AppTheme.Colors.primary)
            .cornerRadius(AppTheme.CornerRadius.medium)
    }
    
    func dangerButtonStyle() -> some View {
        self
            .font(.headline)
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding()
            .background(AppTheme.Colors.danger)
            .cornerRadius(AppTheme.CornerRadius.medium)
    }
}

