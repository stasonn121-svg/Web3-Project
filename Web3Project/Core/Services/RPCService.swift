//
//  RPCService.swift
//  Web3Project
//
//  Created by Станислав Борисов on 21.12.2025.
//

import Foundation
import Web3

struct RPCService {
    private let web3: Web3
    
    init(rpcURL: String = "https://sepolia.infura.io/v3/53d23c925f9047b1837c18f2203e7742") {
        self.web3 = Web3(rpcURL: rpcURL)
    }
    
    /// Получение баланса кошелька в Wei
    func getBalanceWei(address: String) async throws -> BigUInt {
        var normalizedAddress = address.trimmingCharacters(in: .whitespaces)
        if normalizedAddress.hasPrefix("0x") || normalizedAddress.hasPrefix("0X") {
            normalizedAddress = String(normalizedAddress.dropFirst(2))
        }
        
        let ethereumAddress: EthereumAddress
        do {
            ethereumAddress = try EthereumAddress(hex: normalizedAddress, eip55: false)
        } catch {
            throw RPCError.invalidAddress
        }
        
        return try await withCheckedThrowingContinuation { continuation in
            web3.eth.getBalance(address: ethereumAddress, block: .latest) { response in
                if let error = response.error {
                    let errorMessage = self.formatRPCError(error)
                    continuation.resume(throwing: RPCError.rpcError(errorMessage))
                    return
                }
                
                guard let balance = response.result?.quantity else {
                    continuation.resume(throwing: RPCError.invalidResponse)
                    return
                }
                
                continuation.resume(returning: balance)
            }
        }
    }
    
    /// Получение баланса кошелька через Web3.swift
    func getBalance(address: String) async throws -> String {
        // Нормализуем адрес (убираем префикс 0x если есть)
        var normalizedAddress = address.trimmingCharacters(in: .whitespaces)
        if normalizedAddress.hasPrefix("0x") || normalizedAddress.hasPrefix("0X") {
            normalizedAddress = String(normalizedAddress.dropFirst(2))
        }
        
        // Создаем EthereumAddress из строки
        let ethereumAddress: EthereumAddress
        do {
            ethereumAddress = try EthereumAddress(hex: normalizedAddress, eip55: false)
        } catch {
            throw RPCError.invalidAddress
        }
        
        // Получаем баланс через Web3.swift используя continuation для async/await
        return try await withCheckedThrowingContinuation { continuation in
            web3.eth.getBalance(address: ethereumAddress, block: .latest) { response in
                if let error = response.error {
                    let errorMessage = self.formatRPCError(error)
                    continuation.resume(throwing: RPCError.rpcError(errorMessage))
                    return
                }
                
                guard let balance = response.result?.quantity else {
                    continuation.resume(throwing: RPCError.invalidResponse)
                    return
                }
                
                // Конвертируем Wei в ETH
                let balanceInEther = self.formatWeiToEth(wei: balance)
                continuation.resume(returning: balanceInEther)
            }
        }
    }
    
    /// Получение nonce для адреса
    func getTransactionCount(address: String) async throws -> BigUInt {
        var normalizedAddress = address.trimmingCharacters(in: .whitespaces)
        if normalizedAddress.hasPrefix("0x") || normalizedAddress.hasPrefix("0X") {
            normalizedAddress = String(normalizedAddress.dropFirst(2))
        }
        
        let ethereumAddress: EthereumAddress
        do {
            ethereumAddress = try EthereumAddress(hex: normalizedAddress, eip55: false)
        } catch {
            throw RPCError.invalidAddress
        }
        
        return try await withCheckedThrowingContinuation { continuation in
            web3.eth.getTransactionCount(address: ethereumAddress, block: .latest) { response in
                if let error = response.error {
                    let errorMessage = self.formatRPCError(error)
                    continuation.resume(throwing: RPCError.rpcError(errorMessage))
                    return
                }
                
                guard let nonce = response.result?.quantity else {
                    continuation.resume(throwing: RPCError.invalidResponse)
                    return
                }
                
                continuation.resume(returning: nonce)
            }
        }
    }
    
    /// Получение gas price
    func getGasPrice() async throws -> BigUInt {
        return try await withCheckedThrowingContinuation { continuation in
            web3.eth.gasPrice { response in
                if let error = response.error {
                    let errorMessage = self.formatRPCError(error)
                    continuation.resume(throwing: RPCError.rpcError(errorMessage))
                    return
                }
                
                guard let gasPrice = response.result?.quantity else {
                    continuation.resume(throwing: RPCError.invalidResponse)
                    return
                }
                
                continuation.resume(returning: gasPrice)
            }
        }
    }
    
    /// Отправка подписанной транзакции через Web3.swift
    func sendRawTransaction(signedTransaction: EthereumSignedTransaction) async throws -> String {
        return try await withCheckedThrowingContinuation { continuation in
            do {
                try web3.eth.sendRawTransaction(transaction: signedTransaction) { response in
                    if let error = response.error {
                        let errorMessage = self.formatRPCError(error)
                        continuation.resume(throwing: RPCError.rpcError(errorMessage))
                        return
                    }
                    
                    guard let result = response.result else {
                        continuation.resume(throwing: RPCError.invalidResponse)
                        return
                    }
                    
                    continuation.resume(returning: result.hex())
                }
            } catch {
                continuation.resume(throwing: RPCError.rpcError("Ошибка при отправке транзакции: \(error.localizedDescription)"))
            }
        }
    }
    
    /// Форматирование ошибки RPC в понятное сообщение
    private func formatRPCError(_ error: Error) -> String {
        let errorString = String(describing: error)
        
        // Пытаемся извлечь более понятное сообщение об ошибке
        if errorString.contains("insufficient funds") || errorString.contains("insufficient balance") {
            return "Недостаточно средств на балансе"
        }
        
        if errorString.contains("nonce") {
            return "Ошибка nonce. Попробуйте обновить и повторить"
        }
        
        if errorString.contains("gas") {
            return "Ошибка расчета газа. Попробуйте позже"
        }
        
        if errorString.contains("network") || errorString.contains("connection") {
            return "Ошибка подключения к сети. Проверьте интернет"
        }
        
        // Возвращаем локализованное описание если доступно
        if let localizedError = error as? LocalizedError,
           let description = localizedError.errorDescription {
            return description
        }
        
        // Возвращаем описание ошибки
        return error.localizedDescription.isEmpty ? "Неизвестная ошибка RPC" : error.localizedDescription
    }
    
    /// Конвертация ETH в Wei
    func ethToWei(eth: String) -> BigUInt? {
        // Убираем пробелы и нормализуем строку
        let normalizedEth = eth.trimmingCharacters(in: .whitespaces)
        
        // Разделяем на целую и дробную части
        let ethParts = normalizedEth.split(separator: ".")
        guard !ethParts.isEmpty else { return nil }
        
        let divisor = BigUInt(10).power(18)
        var integerPart = BigUInt(0)
        var fractionalPart = BigUInt(0)
        
        // Обрабатываем целую часть
        if let intStr = ethParts.first, !intStr.isEmpty {
            guard let intValue = BigUInt(intStr) else { return nil }
            integerPart = intValue * divisor
        }
        
        // Обрабатываем дробную часть
        if ethParts.count > 1 {
            let fracStr = String(ethParts[1])
            // Ограничиваем до 18 знаков (максимум для Wei)
            let limitedFrac = String(fracStr.prefix(18))
            // Дополняем до 18 знаков нулями справа
            let paddedFrac: String
            if limitedFrac.count < 18 {
                paddedFrac = limitedFrac + String(repeating: "0", count: 18 - limitedFrac.count)
            } else {
                paddedFrac = limitedFrac
            }
            guard let fracValue = BigUInt(paddedFrac) else { return nil }
            fractionalPart = fracValue
        }
        
        return integerPart + fractionalPart
    }
    
    /// Конвертация Wei в ETH
    func weiToEth(wei: BigUInt) -> String {
        return formatWeiToEth(wei: wei)
    }
    
    /// Ручная конвертация Wei в ETH (fallback)
    private func formatWeiToEth(wei: BigUInt) -> String {
        // 1 ETH = 10^18 Wei
        let divisor = BigUInt(10).power(18)
        let (quotient, remainder) = wei.quotientAndRemainder(dividingBy: divisor)
        
        // Форматируем дробную часть с 6 знаками
        // Умножаем остаток на 1_000_000 и делим на divisor для получения 6 знаков
        let fractionalMultiplier = BigUInt(1_000_000)
        let fractional = (remainder * fractionalMultiplier) / divisor
        var fractionalString = String(fractional)
        
        // Дополняем нулями слева до 6 знаков
        while fractionalString.count < 6 {
            fractionalString = "0" + fractionalString
        }
        
        // Убираем завершающие нули
        fractionalString = fractionalString.trimmingCharacters(in: CharacterSet(charactersIn: "0"))
        
        // Если дробная часть пустая, используем "000000"
        let fractionalFormatted = fractionalString.isEmpty ? "000000" : fractionalString
        
        return "\(quotient).\(fractionalFormatted)"
    }
}

enum RPCError: Error, LocalizedError {
    case invalidURL
    case invalidAddress
    case networkError
    case invalidResponse
    case rpcError(String)
    
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Неверный URL RPC"
        case .invalidAddress:
            return "Неверный адрес кошелька"
        case .networkError:
            return "Ошибка сети"
        case .invalidResponse:
            return "Неверный ответ от RPC"
        case .rpcError(let message):
            return "RPC ошибка: \(message)"
        }
    }
}

