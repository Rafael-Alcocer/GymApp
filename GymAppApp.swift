//
//  GymAppApp.swift
//  GymApp
//
//  Created by Axel Rafael Alcocer Lizardi on 15/08/25.
//


import SwiftUI
import SwiftData

@main
struct GymAppApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
                .modelContainer(PersistenceController.shared.container)
        }
    }
}

