//
//  PersistanceController.swift
//  GymApp
//
//  Created by Axel Rafael Alcocer Lizardi on 15/08/25.
//

import SwiftData

@MainActor
final class PersistenceController {
    static let shared = PersistenceController()
    let container: ModelContainer

    init(inMemory: Bool = false) {
        let config = ModelConfiguration(isStoredInMemoryOnly: inMemory)

        // Opción A: variádico (sin array)
        // container = try! ModelContainer(
        //     for: Routine.self, SetBlock.self, WorkoutInterval.self, Session.self,
        //     configurations: config
        // )

        // Opción B: usando Schema explícito (permite array)
        let schema = Schema([Routine.self, SetBlock.self, WorkoutInterval.self, Session.self])
        container = try! ModelContainer(for: schema, configurations: [config])
    }
}
