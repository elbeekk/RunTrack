//
//  RunLiveActivityLiveActivity.swift
//  RunLiveActivity (Widget Extension)
//

import ActivityKit
import WidgetKit
import SwiftUI
import AppIntents

struct RunLiveActivityLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: RunAttributes.self) { context in
            // Lock Screen / Banner
            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 8) {
                    Image(systemName: "figure.run")
                    Text(context.state.isPaused ? "Run (Paused)" : "Run in Progress")
                        .font(.headline)
                    Spacer()
                    // Stop button
                    Button(intent: StopRunIntent()) {
                        Image(systemName: "stop.circle.fill")
                            .symbolRenderingMode(.hierarchical)
                    }
                    .tint(.red)
                    // Pause/Resume button
                    if context.state.isPaused {
                        Button(intent: ResumeRunIntent()) {
                            Image(systemName: "play.circle.fill")
                                .symbolRenderingMode(.hierarchical)
                        }
                        .tint(.green)
                    } else {
                        Button(intent: PauseRunIntent()) {
                            Image(systemName: "pause.circle.fill")
                                .symbolRenderingMode(.hierarchical)
                        }
                        .tint(.yellow)
                    }
                }

                HStack(spacing: 16) {
                    StatColumn(title: "Distance", value: formatDistance(context.state.distanceMeters))
                    StatColumn(title: "Duration", value: formatDuration(context.state.durationSeconds))
                    StatColumn(title: "Pace", value: formatPace(context.state.paceMinutesPerKm))
                }
            }
            .padding(.vertical, 6)
            .activityBackgroundTint(.black.opacity(0.2))
            .activitySystemActionForegroundColor(.white)
        } dynamicIsland: { context in
            DynamicIsland {
                // Expanded: show buttons and full statistics
                DynamicIslandExpandedRegion(.leading) {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack(spacing: 12) {
                            // Stop
                            Button(intent: StopRunIntent()) {
                                Label("Stop", systemImage: "stop.fill")
                            }
                            .tint(.red)

                            if context.state.isPaused {
                                Button(intent: ResumeRunIntent()) {
                                    Label("Resume", systemImage: "play.fill")
                                }
                                .tint(.green)
                            } else {
                                Button(intent: PauseRunIntent()) {
                                    Label("Pause", systemImage: "pause.fill")
                                }
                                .tint(.yellow)
                            }
                        }
                    }
                }
                DynamicIslandExpandedRegion(.trailing) {
                    VStack(alignment: .trailing, spacing: 8) {
                        StatMini(title: "Distance", value: shortDistance(context.state.distanceMeters) + "km")
                        StatMini(title: "Time", value: formatShortDuration(context.state.durationSeconds))
                        StatMini(title: "Pace", value: shortPace(context.state.paceMinutesPerKm) + "/km")
                    }
                }
                DynamicIslandExpandedRegion(.bottom) {
                    // Full-width stats row similar to lock screen
                    HStack(spacing: 16) {
                        StatColumn(title: "Distance", value: formatDistance(context.state.distanceMeters))
                        StatColumn(title: "Duration", value: formatDuration(context.state.durationSeconds))
                        StatColumn(title: "Pace", value: formatPace(context.state.paceMinutesPerKm))
                    }
                    .padding(.top, 2)
                }
            } compactLeading: {
                // Distance in compact leading (e.g., 1.2)
                Text(shortDistance(context.state.distanceMeters))
                    .font(.caption2.monospacedDigit())
            } compactTrailing: {
                // Time in seconds in compact trailing (e.g., 345s)
                Text(shortSeconds(context.state.durationSeconds))
                    .font(.caption2.monospacedDigit())
            } minimal: {
                if context.state.isPaused {
                    Image(systemName: "pause.fill")
                } else {
                    Image(systemName: "figure.run")
                }
            }
        }
    }
}

private struct StatColumn: View {
    let title: String
    let value: String

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
                .font(.caption2)
                .foregroundStyle(.secondary)
            Text(value)
                .font(.body.monospacedDigit())
        }
    }
}

private struct StatMini: View {
    let title: String
    let value: String

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
                .font(.caption2)
                .foregroundStyle(.secondary)
            Text(value)
                .font(.callout.monospacedDigit())
        }
    }
}

// MARK: - Formatting helpers

private func formatDistance(_ meters: Double) -> String {
    let km = meters / 1000.0
    return String(format: "%.2f km", km)
}

private func shortDistance(_ meters: Double) -> String {
    let km = meters / 1000.0
    return String(format: "%.1f", km)
}

private func shortSeconds(_ seconds: TimeInterval) -> String {
    let s = max(0, Int(seconds))
    return "\(s)s"
}

private func formatDuration(_ seconds: TimeInterval) -> String {
    let s = Int(seconds)
    let h = s / 3600
    let m = (s % 3600) / 60
    let sec = s % 60
    if h > 0 {
        return String(format: "%d:%02d:%02d", h, m, sec)
    } else {
        return String(format: "%d:%02d", m, sec)
    }
}

private func formatShortDuration(_ seconds: TimeInterval) -> String {
    let s = Int(seconds)
    let m = (s % 3600) / 60
    let sec = s % 60
    return String(format: "%d:%02d", m, sec)
}

private func formatPace(_ minPerKm: Double) -> String {
    guard minPerKm.isFinite && minPerKm > 0 else { return "--:-- /km" }
    let totalSeconds = Int(minPerKm * 60.0)
    let minutes = totalSeconds / 60
    let seconds = totalSeconds % 60
    return String(format: "%d:%02d /km", minutes, seconds)
}

private func shortPace(_ minPerKm: Double) -> String {
    guard minPerKm.isFinite && minPerKm > 0 else { return "--:--" }
    let totalSeconds = Int(minPerKm * 60.0)
    let minutes = totalSeconds / 60
    let seconds = totalSeconds % 60
    return String(format: "%d:%02d", minutes, seconds)
}
