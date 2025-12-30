//
//  TransactionStatusStyle.swift
//  Web3Project
//
//  Created by Станислав Борисов on 21.12.2025.
//

import SwiftUI
import Foundation

enum TransactionStatusStyle {
    /// Возвращает иконку для статуса транзакции
    static func iconName(for status: TransactionStatus) -> String {
        switch status {
        case .pending:
            return "clock.fill"
        case .confirmed:
            return "checkmark.circle.fill"
        case .failed:
            return "xmark.circle.fill"
        }
    }
    
    /// Возвращает цвет для статуса транзакции
    static func color(for status: TransactionStatus) -> Color {
        switch status {
        case .pending:
            return .orange
        case .confirmed:
            return .green
        case .failed:
            return .red
        }
    }
    
    /// Возвращает текст для статуса транзакции
    static func text(for status: TransactionStatus) -> String {
        switch status {
        case .pending:
            return "Ожидание"
        case .confirmed:
            return "Подтверждена"
        case .failed:
            return "Ошибка"
        }
    }
    
    /// Возвращает цвет фона для бейджа статуса
    static func backgroundColor(for status: TransactionStatus) -> Color {
        return color(for: status).opacity(0.2)
    }
}

