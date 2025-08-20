//
//  RoutineEditorView.swift
//  GymApp
//
//  Created by Axel Rafael Alcocer Lizardi on 15/08/25.
//


import SwiftUI
import SwiftData

struct RoutineEditorView: View {
    @Environment(\.modelContext) private var modelContext
    @StateObject private var vm: RoutineEditorVM
    var onContinue: (Routine) -> Void

    init(onContinue: @escaping (Routine) -> Void) {
        _vm = StateObject(wrappedValue: RoutineEditorVM(modelContext: ModelContext(PersistenceController.shared.container)))
        self.onContinue = onContinue
    }

    var body: some View {
        List {
            // MARK: - Nombre
            Section("NOMBRE RUTINA") {
                TextField("Full Body HIIT", text: $vm.name)
                    .textInputAutocapitalization(.words)
            }

            // MARK: - Bloques
            Section("EJERCICIOS") {
                // 👇 ForEach con BINDINGS reales a cada SetBlock
                ForEach($vm.blocks) { $block in
                    BlockEditorCard(block: $block)
                }
                .onMove(perform: vm.moveBlocks)
                .onDelete(perform: vm.deleteBlocks)

                Button {
                    vm.addBlock()
                } label: {
                    Label("Añadir bloque", systemImage: "plus")
                }
            }

            // MARK: - Validación
            if let msg = vm.validationMessage {
                Section {
                    Text("Por favor corrige:\n\(msg)")
                        .foregroundStyle(.red)
                }
            }

            // MARK: - Continuar
            Section {
                Button("Continuar") {
                    do {
                        let routine = try vm.save()
                        onContinue(routine)
                    } catch { /* la validación ya se muestra arriba */ }
                }
                .buttonStyle(.borderedProminent)
                .disabled(!vm.isValid)
            }
        }
        .navigationTitle("Nueva rutina")
        .toolbar { EditButton() }
    }
}

// MARK: - Editor visual por bloque (con Stepper y Buttons funcionales)
private struct BlockEditorCard: View {
    @Binding var block: SetBlock

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Título del bloque
            TextField("Título del bloque", text: $block.title)
                .font(.headline)

            // Rondas
            Stepper(value: $block.rounds, in: 1...50) {
                HStack {
                    Text("Rondas por ejercicio")
                    Spacer()
                    Text("\(block.rounds)")
                        .monospacedDigit()
                        .foregroundStyle(.secondary)
                }
            }

            // Descanso entre rondas
            Stepper(value: $block.restBetweenRounds, in: 0...600, step: 5) {
                HStack {
                    Text("Descanso entre rondas")
                    Spacer()
                    Text("\(Int(block.restBetweenRounds))s")
                        .monospacedDigit()
                        .foregroundStyle(.secondary)
                }
            }

            Divider().opacity(0.3)

            // Intervalos (bindings reales)
            ForEach($block.intervals) { $it in
                HStack {
                    Text(label(for: it.kind, fallback: it.name))
                    Spacer()
                    // – / + de duración
                    HStack(spacing: 8) {
                        Button {
                            it.duration = max(0, it.duration - 5)
                        } label: {
                            Image(systemName: "minus.circle.fill")
                        }
                        Text("\(Int(it.duration))s")
                            .monospacedDigit()
                            .frame(minWidth: 44, alignment: .center)
                            .foregroundStyle(.secondary)
                        Button {
                            it.duration = min(3600, it.duration + 5)
                        } label: {
                            Image(systemName: "plus.circle.fill")
                        }
                    }
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.vertical, 8)
    }

    private func label(for kind: WorkoutInterval.Kind, fallback: String?) -> String {
        switch kind {
        case .warmUp:   return fallback ?? "Warm-up"
        case .work:     return fallback ?? "Trabajo"
        case .rest:     return fallback ?? "Descanso"
        case .coolDown: return fallback ?? "Cooldown"
        }
    }
}
