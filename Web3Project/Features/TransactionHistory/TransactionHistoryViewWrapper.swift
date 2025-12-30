//
//  TransactionHistoryViewWrapper.swift
//  Web3Project
//
//  Created by Станислав Борисов on 21.12.2025.
//

import SwiftUI
import CoreData
import ComposableArchitecture
import Perception

struct TransactionHistoryViewWrapper: View {
    @Environment(\.managedObjectContext) private var viewContext
    @State private var store = Store(initialState: TransactionHistoryFeature.State()) {
        TransactionHistoryFeature()
    }
    
    var body: some View {
        WithPerceptionTracking {
            @Perception.Bindable var store = store
            TransactionHistoryView(store: store)
                .task {
                    store.send(.onAppear(viewContext))
                }
        }
    }
}

