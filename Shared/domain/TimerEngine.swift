//
//  TimerEngine.swift
//  GymApp
//
//  Created by Axel Rafael Alcocer Lizardi on 15/08/25.
//

import Foundation

// Mantén tu RunState existente
actor TimerEngine {
    struct Step: Sendable {
        let blockIndex: Int
        let roundIndex: Int
        let intervalIndex: Int     // Int.max == descanso entre rondas, usa -1 en la vista si quieres
        let intervalRemaining: Duration
        let routineCompleted: Bool
    }

    private let clock = ContinuousClock()
    private var state = RunState()                 // usa tu RunState.swift
    private var routine: Routine?

    // Línea de tiempo “aplanada”
    private var timeline: [Duration] = []          // duración de cada segmento
    private var indexMap: [(b:Int, r:Int, i:Int)] = [] // mapea cada segmento a (bloque, ronda, intervalo)

    // MARK: - Build
    private func buildTimeline(for routine: Routine) {
        timeline.removeAll(keepingCapacity: true)
        indexMap.removeAll(keepingCapacity: true)

        for (bIdx, blk) in routine.blocks.sorted(by: { $0.order < $1.order }).enumerated() {
            let intervals = blk.intervals.sorted(by: { $0.order < $1.order })
            for r in 0..<max(1, blk.rounds) {
                for it in intervals {
                    timeline.append(.seconds(it.duration))
                    indexMap.append((b:bIdx, r:r, i:it.order))
                }
                if r < blk.rounds - 1, blk.restBetweenRounds > 0 {
                    timeline.append(.seconds(blk.restBetweenRounds))
                    indexMap.append((b:bIdx, r:r, i:Int.max)) // descanso entre rondas
                }
            }
        }
    }

    // MARK: - Control
    func start(routine: Routine) {
        self.routine = routine
        buildTimeline(for: routine)
        state.phase = .running
        state.anchor = clock.now
        state.accumulated = .zero
        state.blockIndex = 0
        state.roundIndex = 0
        state.intervalIndex = 0
        state.logicalClock &+= 1
    }

    func pause() {
        guard state.phase == .running, let anchor = state.anchor else { return }
        state.accumulated += (clock.now - anchor)
        state.anchor = nil
        state.phase = .paused
        state.logicalClock &+= 1
    }

    func resume() {
        guard state.phase == .paused else { return }
        state.anchor = clock.now
        state.phase = .running
        state.logicalClock &+= 1
    }

    func stop() {
        state.phase = .completed
        state.anchor = nil
        state.logicalClock &+= 1
    }

    /// Coloca el tiempo en el **inicio** del bloque indicado (0-based).
    func seek(toBlock target: Int) {
        var acc: Duration = .zero
        guard target > 0 else {
            state.accumulated = .zero
            state.anchor = clock.now
            state.phase = .running
            state.logicalClock &+= 1
            return
        }
        for (idx, map) in indexMap.enumerated() {
            if map.b >= target { break }
            acc += timeline[idx]
        }
        state.accumulated = acc
        state.anchor = clock.now
        state.phase = .running
        state.logicalClock &+= 1
    }

    // MARK: - Lectura
    func currentStep() -> Step {
        guard !timeline.isEmpty else {
            return Step(blockIndex: 0, roundIndex: 0, intervalIndex: 0, intervalRemaining: .zero, routineCompleted: true)
        }

        let elapsed: Duration
        switch state.phase {
        case .running:
            let now = clock.now
            elapsed = state.accumulated + (state.anchor.map { now - $0 } ?? .zero)
        case .paused, .idle, .completed:
            elapsed = state.accumulated
        }

        var acc: Duration = .zero
        for (idx, seg) in timeline.enumerated() {
            let end = acc + seg
            if elapsed < end {
                let map = indexMap[idx]
                return Step(
                    blockIndex: map.b,
                    roundIndex: map.r,
                    intervalIndex: map.i,
                    intervalRemaining: end - elapsed,
                    routineCompleted: false
                )
            }
            acc = end
        }

        return Step(
            blockIndex: indexMap.last?.b ?? 0,
            roundIndex: indexMap.last?.r ?? 0,
            intervalIndex: indexMap.last?.i ?? 0,
            intervalRemaining: .zero,
            routineCompleted: true
        )
    }
}
