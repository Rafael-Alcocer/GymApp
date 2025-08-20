//
//  RoutineEditorViewModel.swift
//  GymApp
//
//  Created by Axel Rafael Alcocer Lizardi on 15/08/25.
//


import SwiftData
import Foundation

@MainActor
final class RoutineEditorVM: ObservableObject {
    @Published var name: String = ""
    @Published var blocks: [SetBlock] = []

    private let modelContext: ModelContext

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }

    // MARK: - Validación
    var validationMessage: String? {
        var msgs: [String] = []
        if name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            msgs.append("Falta el nombre de la rutina.")
        }
        if blocks.isEmpty {
            msgs.append("Agrega al menos un bloque.")
        }
        for (i, b) in blocks.enumerated() where b.title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            msgs.append("El bloque \(i + 1) no tiene título.")
        }
        return msgs.isEmpty ? nil : msgs.map { "• \($0)" }.joined(separator: "\n")
    }

    var isValid: Bool { validationMessage == nil }

    // MARK: - Operaciones sobre bloques
    func addBlock() {
        let order = blocks.count
        let intervals: [WorkoutInterval] = [
            WorkoutInterval(name: "Warmup",   kind: .warmUp,   duration: 60, order: 0),
            WorkoutInterval(name: "Trabajo",  kind: .work,     duration: 30, order: 1),
            WorkoutInterval(name: "Descanso", kind: .rest,     duration: 30, order: 2),
            WorkoutInterval(name: "Cooldown", kind: .coolDown, duration: 60, order: 3)
        ]
        let block = SetBlock(
            title: "Block \(order + 1)",
            rounds: 1,
            intervals: intervals,
            restBetweenRounds: 0,
            order: order
        )
        blocks.append(block)
    }

    func moveBlocks(from source: IndexSet, to destination: Int) {
        blocks.move(fromOffsets: source, toOffset: destination)
        normalizeOrders()
    }

    func deleteBlocks(at offsets: IndexSet) {
        blocks.remove(atOffsets: offsets)
        normalizeOrders()
    }

    private func normalizeOrders() {
        for i in blocks.indices {
            blocks[i].order = i
            for j in blocks[i].intervals.indices {
                blocks[i].intervals[j].order = j
            }
        }
    }

    // MARK: - Guardar
    func save() throws -> Routine {
        guard isValid else { throw NSError(domain: "RoutineEditor", code: 1) }
        var routine = Routine(name: name, blocks: blocks)
        routine.blocks = routine.blocks.sorted { $0.order < $1.order }
        modelContext.insert(routine)
        try modelContext.save()
        return routine
    }
}
