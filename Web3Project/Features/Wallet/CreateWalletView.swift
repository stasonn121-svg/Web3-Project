//
//  CreateWalletView.swift
//  Web3Project
//
//  Created by Станислав Борисов on 21.12.2025.
//

import SwiftUI

struct CreateWalletView: View {
    @Binding var showCreation: Bool
    
    var body: some View {
        EmptyStateView(
            icon: "wallet.pass",
            title: "У вас еще нет кошелька",
            description: "Создайте новый Ethereum кошелек для начала работы",
            buttonTitle: "Создать кошелек",
            buttonIcon: "plus.circle.fill",
            onButtonTap: { showCreation = true }
        )
    }
}

