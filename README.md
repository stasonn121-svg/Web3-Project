# Web3Project

Приложение для работы с Ethereum кошельками, построенное на архитектуре TCA (The Composable Architecture).

## Структура проекта

```
Web3Project/
├── App/
│   ├── AppFeature.swift          # Главный Feature с состоянием всего приложения
│   └── MainTabView.swift         # Главный TabView
├── Features/
│   ├── Wallet/
│   │   ├── WalletFeature.swift   # Feature для кошелька (State, Action, Reducer)
│   │   └── WalletView.swift      # View для кошелька
│   ├── WalletCreation/
│   │   ├── WalletCreationFeature.swift
│   │   └── WalletCreationView.swift
│   ├── WalletKeys/
│   │   ├── WalletKeysFeature.swift
│   │   └── WalletKeysView.swift
│   ├── Settings/
│   │   ├── SettingsFeature.swift
│   │   └── SettingsView.swift
│   └── Test/
│       ├── TestFeature.swift
│       ├── TestView.swift
│       └── TestScreen*.swift     # Тестовые экраны
├── Core/
│   └── Services/
│       ├── WalletService.swift   # Сервис для работы с кошельком
│       └── KeychainService.swift # Сервис для работы с Keychain
└── Shared/
    └── Utilities/
        └── Dependencies.swift    # Настройка зависимостей TCA
```

## Установка зависимостей

### Добавление TCA через Xcode

1. Откройте проект в Xcode
2. Выберите проект в навигаторе
3. Перейдите на вкладку "Package Dependencies"
4. Нажмите "+" для добавления пакета
5. Введите URL: `https://github.com/pointfreeco/swift-composable-architecture`
6. Выберите версию (рекомендуется последняя стабильная)
7. Нажмите "Add Package"
8. Убедитесь, что пакет добавлен к таргету Web3Project

### Альтернативный способ (через Package.swift)

Если вы используете Swift Package Manager напрямую, зависимости уже настроены в `Package.swift`.

## Функциональность

- ✅ Создание Ethereum кошелька
- ✅ Генерация seed-фразы (12 слов)
- ✅ Отображение seed-фразы один раз (не сохраняется)
- ✅ Отображение приватного и публичного ключей
- ✅ Безопасное хранение приватного ключа в Keychain
- ✅ Навигация между экранами через TabView и NavigationView
- ✅ Архитектура TCA для управления состоянием

## Архитектура TCA

Проект использует The Composable Architecture (TCA) от Point-Free:

- **State** - состояние каждого Feature
- **Action** - действия, которые могут быть выполнены
- **Reducer** - логика обработки действий и обновления состояния
- **Store** - хранилище состояния и действий
- **Dependencies** - внедрение зависимостей через `@Dependency`

## Основные компоненты

### WalletService
Сервис для работы с кошельком:
- Генерация мнемонической фразы
- Создание кошелька
- Получение ключей
- Проверка существования кошелька

### KeychainService
Сервис для безопасного хранения данных:
- Сохранение приватного ключа
- Получение приватного ключа
- Удаление приватного ключа

## Безопасность

- Приватный ключ хранится в Keychain с флагом `kSecAttrAccessibleWhenUnlockedThisDeviceOnly`
- Seed-фраза показывается только один раз и не сохраняется
- Все криптографические операции выполняются локально

## Требования

- iOS 17.0+
- macOS 14.0+
- Xcode 15.0+
- Swift 5.9+

## Лицензия

Проект создан для образовательных целей.


