//
//  Web3ProjectApp.swift
//  Web3Project
//
//  Created by Станислав Борисов on 21.12.2025.
//

import SwiftUI
import CoreData
import ComposableArchitecture

@main
struct Web3ProjectApp: App {
    let persistenceController = CoreDataStack.shared
    
    var body: some Scene {
        WindowGroup {
            MainTabView(
                store: Store(initialState: AppFeature.State()) {
                    AppFeature()
                }
            )
            .environment(\.managedObjectContext, persistenceController.viewContext)
        }
    }
}
