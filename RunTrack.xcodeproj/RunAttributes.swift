//
//  RunAttributes.swift
//  Shared between App and Widget Extension
//
//  Created by You on 12/11/25.
//

import Foundation
import ActivityKit

public struct RunAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable {
        // Dynamic (changing) properties for the Live Activity
        public var distanceMeters: Double
        public var durationSeconds: TimeInterval
        public var paceMinutesPerKm: Double
        public var isPaused: Bool
        public var lastUpdated: Date

        public init(
            distanceMeters: Double,
            durationSeconds: TimeInterval,
            paceMinutesPerKm: Double,
            isPaused: Bool,
            lastUpdated: Date
        ) {
            self.distanceMeters = distanceMeters
            self.durationSeconds = durationSeconds
            self.paceMinutesPerKm = paceMinutesPerKm
            self.isPaused = isPaused
            self.lastUpdated = lastUpdated
        }
    }

    // Fixed (non-changing) properties for the activity
    public var runID: UUID
    public var startedAt: Date

    public init(runID: UUID, startedAt: Date) {
        self.runID = runID
        self.startedAt = startedAt
    }
}
