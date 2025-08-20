//
//  TimerScreenViewModel.swift
//  GymApp
//
//  Created by Axel Rafael Alcocer Lizardi on 15/08/25.
//

import Foundation
import Combine

@MainActor
final class TimerScreenVM: ObservableObject {
    // Entrada
    private(set) var routine: Routine
    private let startAtBlock: Int

    // Motor
    private let engine = TimerEngine()
    private var uiTimer: Timer?

    // UI
    @Published var headerTitle: String                 // tu título principal (p. ej. "A")
    @Published var routineName: String                 // 👈 nombre de la rutina para el header
    @Published var currentExerciseName: String = ""    // 👈 nombre del ejercicio/intervalo actual
    @Published var bigTime: String = "00:00"
    @Published var subLabel: String = "Listo"
    @Published var roundText: String = ""
    @Published var isRunning: Bool = false

    // Bloque/intervalo actuales (para tarjetas)
    @Published var currentBlock: SetBlock

    // Índices previos para detectar cambios
    private var lastBlockIndex: Int = -1
    private var lastRoundIndex: Int = -1
    private var lastIntervalIndex: Int = -1

    // Para no repetir el beep en 3-2-1
    private var lastCountdownSecond: Int = -1

    init(routine: Routine, blockIndex: Int = 0) {
        self.routine = routine
        self.startAtBlock = max(0, blockIndex)

        let ordered = routine.blocks.sorted { $0.order < $1.order }
        self.currentBlock = ordered[ordered.indices.contains(blockIndex) ? blockIndex : 0]

        self.headerTitle = routine.name                   // o el título que uses
        self.routineName = routine.name                   // 👈 queda disponible para la vista
        self.roundText = "Ronda 0/\(currentBlock.rounds)"
    }

    deinit { uiTimer?.invalidate() }

    // MARK: - Controles
    func start() {
        Task {
            await engine.start(routine: routine)
            if startAtBlock > 0 { await engine.seek(toBlock: startAtBlock) }
        }
        isRunning = true
        scheduleUITimer()
    }

    func toggle() { isRunning ? pause() : resume() }

    func pause() {
        Task { await engine.pause() }
        isRunning = false
        lastCountdownSecond = -1
    }

    func resume() {
        Task { await engine.resume() }
        isRunning = true
    }

    func stop() {
        Task { await engine.stop() }
        uiTimer?.invalidate()
        uiTimer = nil
        isRunning = false
        subLabel = "Listo"
        bigTime = "00:00"
        lastBlockIndex = -1
        lastRoundIndex = -1
        lastIntervalIndex = -1
        lastCountdownSecond = -1
        currentExerciseName = ""   // limpia el nombre
    }

    // MARK: - UI Timer
    private func scheduleUITimer() {
        uiTimer?.invalidate()
        uiTimer = Timer.scheduledTimer(withTimeInterval: 0.2, repeats: true) { [weak self] _ in
            guard let self else { return }
            Task { await self.tick() }
        }
        RunLoop.main.add(uiTimer!, forMode: .common)
    }

    private func tick() async {
        let step = await engine.currentStep()

        // Rutina completa
        if step.routineCompleted {
            SoundService.shared.playBeep()
            HapticsService.success()
            await MainActor.run {
                self.subLabel = "Completado"
                self.bigTime = "00:00"
                self.isRunning = false
            }
            stop()
            return
        }

        // Cambio de bloque
        if step.blockIndex != lastBlockIndex {
            let ordered = routine.blocks.sorted { $0.order < $1.order }
            if ordered.indices.contains(step.blockIndex) {
                currentBlock = ordered[step.blockIndex]
            }
            roundText = "Ronda \(step.roundIndex + 1)/\(currentBlock.rounds)"
            lastCountdownSecond = -1

            if lastBlockIndex >= 0 {
                SoundService.shared.playBeep()
                HapticsService.change()
                await MainActor.run {
                    self.pause()
                    self.subLabel = "Siguiente bloque listo"
                }
                lastBlockIndex = step.blockIndex
                return
            }
            lastBlockIndex = step.blockIndex
        }

        // Cambio de intervalo o de ronda
        if step.roundIndex != lastRoundIndex || step.intervalIndex != lastIntervalIndex {
            lastRoundIndex = step.roundIndex
            lastIntervalIndex = step.intervalIndex
            SoundService.shared.playBeep()
            HapticsService.change()
            lastCountdownSecond = -1

            if step.intervalIndex == -1 {
                subLabel = "Descanso entre rondas"
                currentExerciseName = ""  // No hay ejercicio en descanso entre rondas
            } else if let it = currentBlock.intervals.first(where: { $0.order == step.intervalIndex }) {
                subLabel = label(for: it.kind, name: it.name)
                // 👇 nombre del ejercicio/intervalo (si hay nombre)
                currentExerciseName = it.name ?? label(for: it.kind, name: nil)
            } else {
                subLabel = "Intervalo"
                currentExerciseName = "Intervalo"
            }
        }

        // Beep 3-2-1
        let remainingSec = Int(step.intervalRemaining.components.seconds)
        if remainingSec > 0 && remainingSec <= 3 && remainingSec != lastCountdownSecond {
            SoundService.shared.playBeep()
            HapticsService.change()
            lastCountdownSecond = remainingSec
        }

        // Actualiza UI
        bigTime = format(Double(step.intervalRemaining.components.seconds))
        roundText = "Ronda \(step.roundIndex + 1)/\(currentBlock.rounds)"
    }

    // MARK: - Helpers
    private func format(_ seconds: TimeInterval) -> String {
        let s = max(0, Int(seconds.rounded(.up)))
        return String(format: "%02d:%02d", s / 60, s % 60)
    }

    private func label(for kind: WorkoutInterval.Kind, name: String?) -> String {
        switch kind {
        case .warmUp:   return name ?? "Warm-up"
        case .work:     return name ?? "Work"
        case .rest:     return name ?? "Rest"
        case .coolDown: return name ?? "Cool-down"
        }
    }

    // MARK: - Datos para tarjetas (bloque actual)
    var workDurationPerRound: TimeInterval {
        currentBlock.intervals.filter { $0.kind == .work }.map(\.duration).reduce(0, +)
    }
    var restDurationPerRound: TimeInterval {
        currentBlock.intervals.filter { $0.kind == .rest }.map(\.duration).reduce(0, +)
    }
    var exercisesCount: Int { currentBlock.intervals.filter { $0.kind == .work }.count }
    var roundsCount: Int { currentBlock.rounds }
    var roundReset: TimeInterval { currentBlock.restBetweenRounds }
}
