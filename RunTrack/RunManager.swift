//
//  RunManager.swift
//  RunTrack
//
//  Created by Elbek Mirzamakhmudov on 12/11/25.
//

import Foundation
internal import CoreLocation
import Combine
import ActivityKit

class RunManager: ObservableObject {
    // Published state
    @Published var isRunning = false
    @Published var isPaused = false
    @Published var distance: Double = 0  // in meters
    @Published var duration: TimeInterval = 0  // in seconds
    @Published var pace: Double = 0  // minutes per kilometer
    @Published var route: [CLLocation] = []

    private var timer: Timer?
    private var startTime: Date?

    // Live Activity
    private var activity: Activity<RunAttributes>?
    private var lastActivityUpdate: Date = .distantPast

    // MARK: - Run lifecycle

    func startRun() {
        isRunning = true
        isPaused = false
        startTime = Date()
        route.removeAll()
        distance = 0
        duration = 0
        pace = 0

        // Start timer to update duration
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            self?.updateDuration()
        }

        // Request Live Activity
        startLiveActivity()
    }

    func pauseRun() {
        isPaused = true
        timer?.invalidate()
        // Reflect pause in Live Activity
        pushLiveActivityUpdate(throttled: false)
    }

    func resumeRun() {
        isPaused = false
        startTime = Date().addingTimeInterval(-duration)

        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            self?.updateDuration()
        }

        // Reflect resume in Live Activity
        pushLiveActivityUpdate(throttled: false)
    }

    func stopRun() {
        isRunning = false
        isPaused = false
        timer?.invalidate()

        // End Live Activity with final state
        endLiveActivity()
    }

    // MARK: - Location handling

    func addLocation(_ location: CLLocation) {
        guard isRunning, !isPaused else { return }

        if let lastLocation = route.last {
            distance += location.distance(from: lastLocation)
        }

        route.append(location)
        calculatePace()

        // Update Live Activity (throttle to reduce overhead)
        pushLiveActivityUpdate(throttled: true)
    }

    // MARK: - Time & pace

    private func updateDuration() {
        guard let startTime = startTime else { return }
        duration = Date().timeIntervalSince(startTime)
        calculatePace()

        // Update Live Activity (throttle)
        pushLiveActivityUpdate(throttled: true)
    }

    private func calculatePace() {
        let distanceInKm = distance / 1000
        guard distanceInKm > 0 else {
            pace = 0
            return
        }
        let durationInMinutes = duration / 60
        pace = durationInMinutes / distanceInKm  // min/km
    }

    // MARK: - Live Activity helpers

    private func startLiveActivity() {
        guard ActivityAuthorizationInfo().areActivitiesEnabled else { return }

        let attributes = RunAttributes(runID: UUID(), startedAt: Date())
        let initialState = RunAttributes.ContentState(
            distanceMeters: distance,
            durationSeconds: duration,
            paceMinutesPerKm: pace,
            isPaused: isPaused,
            lastUpdated: Date()
        )

        do {
            activity = try Activity.request(
                attributes: attributes,
                content: .init(state: initialState, staleDate: nil),
                pushType: nil // local-only updates
            )
        } catch {
            // Handle failure to start live activity if needed (e.g., log)
            print("Failed to start Live Activity: \(error)")
        }
    }

    private func pushLiveActivityUpdate(throttled: Bool) {
        guard let activity else { return }

        let now = Date()
        if throttled {
            // Simple throttle: update at most every 1.0 seconds
            guard now.timeIntervalSince(lastActivityUpdate) > 1.0 else { return }
        }
        lastActivityUpdate = now

        let state = RunAttributes.ContentState(
            distanceMeters: distance,
            durationSeconds: duration,
            paceMinutesPerKm: pace,
            isPaused: isPaused,
            lastUpdated: now
        )

        Task {
            await activity.update(using: state)
        }
    }

    private func endLiveActivity() {
        guard let activity else { return }
        let finalState = RunAttributes.ContentState(
            distanceMeters: distance,
            durationSeconds: duration,
            paceMinutesPerKm: pace,
            isPaused: false,
            lastUpdated: Date()
        )
        Task {
            await activity.end(using: finalState, dismissalPolicy: .default)
        }
        self.activity = nil
    }
}
