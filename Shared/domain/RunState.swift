//
//  RunState.swift
//  GymApp
//
//  Created by Axel Rafael Alcocer Lizardi on 15/08/25.
//

import Foundation

public struct RunState: Codable, Sendable {
    public enum Phase: String, Codable, Sendable { case idle, running, paused, completed }
    public var phase: Phase = .idle
    public var routineId: UUID?
    public var blockIndex: Int = 0
    public var roundIndex: Int = 0
    public var intervalIndex: Int = 0
    
    public var anchor: ContinuousClock.Instant? // inicio de running/último resume
    public var accumulated: Duration = .zero    // suma antes de pausar
    public var logicalClock: UInt64 = 0         // monotónico para sync/merge
}
