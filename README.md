//
//  README.md
//  RunTrack
//
//  Created by Elbek Mirzamakhmudov on 18/11/25.
//

# RunTrack

RunTrack is an iOS run tracking application built with SwiftUI and SwiftData. It features a Live Activity with Dynamic Island support and widgets powered by WidgetKit and AppIntents. Track your run on a live map, view distance, duration, and pace, and control the session from the Lock Screen or Dynamic Island.

## Features

- SwiftUI iOS app
  - Start, pause, resume, stop a run
  - Live map with user location
  - Route polyline rendering
  - Distance, duration, pace metrics (monospaced formatting)
  - Simple status indicators and permission handling

- Live Activity (ActivityKit + WidgetKit)
  - Lock Screen presentation with live stats
  - Dynamic Island support (compact, minimal, expanded)
  - Pause, Resume, Stop controls via AppIntents

## Project Structure

- App target (RunTrack)
  - RunTrackApp.swift — SwiftUI App entry, SwiftData ModelContainer
  - ContentView.swift — Map, metrics, and controls
  - Item.swift — Example SwiftData model (in schema)
  - (Expected) LocationManager.swift — CoreLocation wrapper
  - (Expected) RunManager.swift — Run session logic and metrics

- Widget Extension target (RunLiveActivity)
  - RunLiveActivityBundle.swift — Widget bundle entry
  - RunLiveActivity.swift — Standard AppIntent widget (sample config/timeline)
  - RunLiveActivityControl.swift — Control widget (toggle example)
  - RunLiveActivityLiveActivity.swift — ActivityKit Live Activity + Dynamic Island UI
  - AppIntent.swift — ConfigurationAppIntent for the standard widget
  - RunControlIntents.swift — Pause/Resume/Stop AppIntents (NotificationCenter broadcast)
  - RunAttributes.swift — ActivityAttributes (shared model for Live Activity)

## How It Works

- In-App Tracking
  - ContentView displays a Map with the user’s location and a polyline route.
  - A bottom panel shows Distance, Time, and Pace, with controls to start/pause/resume/stop.
  - ContentView forwards new locations to RunManager via addLocation(_:).

- Live Activity
  - Attributes: RunAttributes with fixed fields (runID, startedAt) and ContentState:
    - distanceMeters, durationSeconds, paceMinutesPerKm, isPaused, lastUpdated
  - UI:
    - Lock Screen view shows title, control buttons, and three stat columns.
    - Dynamic Island provides compact, minimal, and expanded regions with stats and controls.
  - Controls:
    - AppIntents (PauseRunIntent, ResumeRunIntent, StopRunIntent) post NotificationCenter events.
    - The app observes these to control RunManager.
