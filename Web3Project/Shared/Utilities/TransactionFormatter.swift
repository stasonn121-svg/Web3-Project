//
//  TransactionFormatter.swift
//  Web3Project
//
//  Created by Станислав Борисов on 21.12.2025.
//

import Foundation

enum TransactionFormatter {
    /// Сокращает Ethereum адрес до формата "0x1234...5678"
    static func shortenedAddress(_ address: String) -> String {
        guard address.count > 10 else { return address }
        let prefix = String(address.prefix(6))
        let suffix = String(address.suffix(4))
        return "\(prefix)...\(suffix)"
    }
    
    /// Форматирует дату в короткий формат с временем
    static func formattedDateShort(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .short
        formatter.timeStyle = .short
        formatter.locale = Locale(identifier: "ru_RU")
        return formatter.string(from: date)
    }
    
    /// Форматирует дату в длинный формат с временем
    static func formattedDateLong(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .long
        formatter.timeStyle = .medium
        formatter.locale = Locale(identifier: "ru_RU")
        return formatter.string(from: date)
    }
    
    /// Форматирует сумму ETH с единицей измерения
    static func formattedAmount(_ amount: String) -> String {
        return "\(amount) ETH"
    }
}

