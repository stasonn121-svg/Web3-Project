//
//  WalletService.swift
//  Web3Project
//
//  Created by Станислав Борисов on 21.12.2025.
//

import Foundation
import WalletCore
import Web3

struct WalletService {
    private let keychainService = KeychainService()
    private let rpcService = RPCService()
    
    // Генерация мнемонической фразы (12 слов) используя WalletCore
    func generateMnemonic() -> [String] {
        // Создаем новый HDWallet и получаем из него мнемоническую фразу
        guard let wallet = HDWallet(strength: 128, passphrase: "") else {
            return []
        }
        return wallet.mnemonic.components(separatedBy: " ")
    }
    
    // Создание кошелька из мнемонической фразы используя WalletCore
    func createWallet(from mnemonic: [String]) -> (privateKey: String, publicKey: String, address: String)? {
        let mnemonicString = mnemonic.joined(separator: " ")
        
        // Создаем HDWallet из мнемоники
        guard let wallet = HDWallet(mnemonic: mnemonicString, passphrase: "") else {
            print("Не удалось создать HDWallet из мнемоники")
            return nil
        }
        
        // Получаем приватный ключ для Ethereum
        let coinType = CoinType.ethereum
        let privateKey = wallet.getKeyForCoin(coin: coinType)
        let privateKeyData = privateKey.data
        let privateKeyHex = privateKeyData.hexString
        
        // Получаем адрес Ethereum
        let address = wallet.getAddressForCoin(coin: coinType)
        
        // Получаем публичный ключ из приватного ключа
        let publicKey = privateKey.getPublicKeySecp256k1(compressed: false)
        let publicKeyHex = publicKey.data.hexString
        
        // Сохраняем приватный ключ в Keychain
        if keychainService.savePrivateKey(privateKeyHex) {
            return (privateKeyHex, publicKeyHex, address)
        }
        
        return nil
    }
    
    // Создание нового кошелька со случайным приватным ключом используя WalletCore
    func createNewWallet() -> (privateKey: String, publicKey: String, address: String, mnemonic: [String])? {
        // Создаем новый HDWallet
        guard let wallet = HDWallet(strength: 128, passphrase: "") else {
            print("Не удалось создать HDWallet")
            return nil
        }
        
        // Получаем мнемоническую фразу из кошелька
        let mnemonic = wallet.mnemonic.components(separatedBy: " ")
        
        // Получаем приватный ключ для Ethereum
        let coinType = CoinType.ethereum
        let privateKey = wallet.getKeyForCoin(coin: coinType)
        let privateKeyData = privateKey.data
        let privateKeyHex = privateKeyData.hexString
        
        // Получаем адрес Ethereum
        let address = wallet.getAddressForCoin(coin: coinType)
        
        // Получаем публичный ключ из приватного ключа
        let publicKey = privateKey.getPublicKeySecp256k1(compressed: false)
        let publicKeyHex = publicKey.data.hexString
        
        // Сохраняем приватный ключ в Keychain
        if keychainService.savePrivateKey(privateKeyHex) {
            return (privateKeyHex, publicKeyHex, address, mnemonic)
        }
        
        return nil
    }
    
    // Получение приватного ключа
    func getPrivateKey() -> String? {
        return keychainService.getPrivateKey()
    }
    
    // Получение адреса кошелька из приватного ключа используя WalletCore
    func getAddress() -> String? {
        guard let privateKeyHex = getPrivateKey() else { return nil }
        guard let privateKeyData = Data(hexString: privateKeyHex) else { return nil }
        
        // Создаем PrivateKey из hex строки
        guard let privateKey = PrivateKey(data: privateKeyData) else {
            return nil
        }
        
        // Получаем публичный ключ
        let publicKey = privateKey.getPublicKeySecp256k1(compressed: false)
        
        // Получаем адрес Ethereum из публичного ключа
        let coinType = CoinType.ethereum
        let address = AnyAddress(publicKey: publicKey, coin: coinType)
        return address.description
    }
    
    // Проверка существования кошелька
    func hasWallet() -> Bool {
        return getPrivateKey() != nil
    }
    
    // Удаление кошелька
    func deleteWallet() -> Bool {
        return keychainService.deletePrivateKey()
    }
    
    // Получение баланса кошелька через Web3.swift
    func getBalance(address: String) async throws -> String {
        return try await rpcService.getBalance(address: address)
    }
    
    // Структура для возврата данных транзакции
    struct TransactionData: Equatable {
        let hash: String
        let fromAddress: String
        let toAddress: String
        let amount: String
        let amountWei: String
        let gasPrice: String
        let gasLimit: String
        let nonce: String
    }
    
    // Отправка транзакции через Web3.swift
    func sendTransaction(
        to: String,
        amount: String, // в ETH
        gasLimit: BigUInt = BigUInt(21000) // стандартный gas limit для простой транзакции
    ) async throws -> TransactionData {
        guard let fromAddress = getAddress() else {
            throw TransactionError.addressNotFound
        }
        
        guard let privateKeyHex = getPrivateKey() else {
            throw TransactionError.privateKeyNotFound
        }
        
        // Получаем баланс кошелька напрямую в Wei для точности
        let balanceWei: BigUInt
        do {
            balanceWei = try await rpcService.getBalanceWei(address: fromAddress)
        } catch {
            throw TransactionError.invalidBalance
        }
        
        // Получаем nonce и gas price
        let nonce = try await rpcService.getTransactionCount(address: fromAddress)
        let gasPrice = try await rpcService.getGasPrice()
        
        // Конвертируем amount в Wei
        guard let amountWei = rpcService.ethToWei(eth: amount) else {
            throw TransactionError.invalidAmount
        }
        
        // Рассчитываем общую стоимость транзакции (amount + gas fee)
        let gasFee = gasPrice * gasLimit
        let totalCost = amountWei + gasFee
        
        // Проверяем, достаточно ли средств
        if balanceWei < totalCost {
            let balanceNeeded = rpcService.weiToEth(wei: totalCost)
            let currentBalance = rpcService.weiToEth(wei: balanceWei)
            throw TransactionError.insufficientFunds(
                currentBalance: currentBalance,
                needed: balanceNeeded,
                gasFee: rpcService.weiToEth(wei: gasFee)
            )
        }
        
        // Нормализуем адрес получателя
        var normalizedTo = to.trimmingCharacters(in: .whitespaces)
        if normalizedTo.hasPrefix("0x") || normalizedTo.hasPrefix("0X") {
            normalizedTo = String(normalizedTo.dropFirst(2))
        }
        
        // Создаем EthereumAddress для получателя
        let toAddress: EthereumAddress
        do {
            toAddress = try EthereumAddress(hex: normalizedTo, eip55: false)
        } catch {
            throw TransactionError.invalidAddress
        }
        
        let signedTransaction: EthereumSignedTransaction
        do {
            // Создаем транзакцию через Web3.swift
            let transaction = EthereumTransaction(
                nonce: try EthereumQuantity(nonce),
                gasPrice: try EthereumQuantity(gasPrice),
                gasLimit: try EthereumQuantity(gasLimit),
                to: toAddress,
                value: try EthereumQuantity(amountWei),
                data: EthereumData(Bytes())
            )
            
            // Подписываем транзакцию приватным ключом
            let privateKeyModel = try EthereumPrivateKey(hexPrivateKey: privateKeyHex)
            let chainId = BigUInt(11155111)
            signedTransaction = try transaction.sign(with: privateKeyModel, chainId:  try EthereumQuantity(chainId))
        } catch {
            // Улучшаем сообщение об ошибке подписи
            let errorMessage = "Ошибка подписи транзакции: \(error.localizedDescription)"
            throw TransactionError.signingFailedWithMessage(errorMessage)
        }
        
        // Отправляем транзакцию
        let txHash = try await rpcService.sendRawTransaction(signedTransaction: signedTransaction)
        
        // Возвращаем данные транзакции
        return TransactionData(
            hash: txHash,
            fromAddress: fromAddress,
            toAddress: to,
            amount: amount,
            amountWei: String(amountWei),
            gasPrice: String(gasPrice),
            gasLimit: String(gasLimit),
            nonce: String(nonce)
        )
    }
}

enum TransactionError: Error, LocalizedError {
    case addressNotFound
    case privateKeyNotFound
    case invalidAmount
    case invalidAddress
    case invalidBalance
    case insufficientFunds(currentBalance: String, needed: String, gasFee: String)
    case signingFailed
    case signingFailedWithMessage(String)
    
    var errorDescription: String? {
        switch self {
        case .addressNotFound:
            return "Адрес кошелька не найден"
        case .privateKeyNotFound:
            return "Приватный ключ не найден"
        case .invalidAmount:
            return "Неверная сумма транзакции"
        case .invalidAddress:
            return "Неверный адрес получателя"
        case .invalidBalance:
            return "Не удалось получить баланс кошелька"
        case .insufficientFunds(let currentBalance, let needed, let gasFee):
            return "Недостаточно средств. Баланс: \(currentBalance) ETH. Требуется: \(needed) ETH (включая комиссию \(gasFee) ETH)"
        case .signingFailed:
            return "Ошибка подписи транзакции"
        case .signingFailedWithMessage(let message):
            return message
        }
    }
}

// Расширение для конвертации hex строки в Data
extension Data {
    init?(hexString: String) {
        let hex = hexString.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        guard hex.count % 2 == 0 else { return nil }
        
        var data = Data()
        var index = hex.startIndex
        
        while index < hex.endIndex {
            let nextIndex = hex.index(index, offsetBy: 2)
            let byteString = hex[index..<nextIndex]
            guard let byte = UInt8(byteString, radix: 16) else { return nil }
            data.append(byte)
            index = nextIndex
        }
        
        self = data
    }
}

// Расширение для конвертации Data в hex строку
extension Data {
    var hexString: String {
        return map { String(format: "%02x", $0) }.joined()
    }
}
