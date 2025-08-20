//
//  Models.swift
//  GymApp
//
//  Created by Axel Rafael Alcocer Lizardi on 15/08/25.
//

import SwiftData
import Foundation

@Model
final class Routine: Identifiable, Hashable, Sendable {
    @Attribute(.unique) var id: UUID
    var name: String
    var localeNames: [String:String]
    @Relationship(deleteRule: .cascade) var blocks: [SetBlock]
    var createdAt: Date
    var updatedAt: Date
    var version: Int
    
    init(id: UUID = UUID(), name: String, blocks: [SetBlock] = []) {
        self.id = id
        self.name = name
        self.blocks = blocks
        self.createdAt = .now
        self.updatedAt = .now
        self.version = 1
        self.localeNames = [:]
    }
}

@Model
final class SetBlock: Identifiable, Hashable, Sendable {
    @Attribute(.unique) var id: UUID
    var title: String
    var rounds: Int
    @Relationship(deleteRule: .cascade) var intervals: [WorkoutInterval]
    var restBetweenRounds: TimeInterval
    var order: Int
    
    init(
        id: UUID = UUID(),
        title: String,
        rounds: Int,
        intervals: [WorkoutInterval],
        restBetweenRounds: TimeInterval,
        order: Int
    ) {
        self.id = id
        self.title = title
        self.rounds = rounds
        self.intervals = intervals
        self.restBetweenRounds = restBetweenRounds   // ← estaba "this."
        self.order = order
    }
}

@Model
final class WorkoutInterval: Identifiable, Hashable, Sendable {
    enum Kind: String, Codable, Sendable { case warmUp, work, rest, coolDown }
    @Attribute(.unique) var id: UUID
    var name: String
    var kindRaw: String
    var duration: TimeInterval
    var order: Int
    
    var kind: Kind {
        get { Kind(rawValue: kindRaw) ?? .work }
        set { kindRaw = newValue.rawValue }
    }
    
    init(id: UUID = UUID(), name: String, kind: Kind, duration: TimeInterval, order: Int) {
        self.id = id
        self.name = name
        self.kindRaw = kind.rawValue
        self.duration = duration
        self.order = order
    }
}

@Model
final class Session: Identifiable, Hashable, Sendable {
    @Attribute(.unique) var id: UUID
    var routineId: UUID
    var startedAt: Date
    var endedAt: Date?
    var totalActive: TimeInterval
    var totalRest: TimeInterval
    var roundsCompleted: Int
    var calories: Double?
    var avgHeartRate: Double?
    
    init(routineId: UUID, startedAt: Date = .now) {
        self.id = UUID()
        self.routineId = routineId
        self.startedAt = startedAt
        self.totalActive = 0
        self.totalRest = 0
        self.roundsCompleted = 0
    }
}
