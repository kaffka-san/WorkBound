# iOS App Spec — Work Time Remaining Tracker

## Goal
Build a simple iOS app that helps me avoid staying at work for more than 8 hours.

The app should automatically detect when I arrive at my workplace, start an 8-hour work timer, and show how much time is left before I should leave. It should also allow me to start the timer manually. The app must support **Live Activity** so I can always see the remaining time from the Lock Screen / Dynamic Island.

---

## Product Summary
This app is a personal work-time boundary assistant.

Main use case:
- I arrive at work
- The app detects I am at my job location
- It starts an 8-hour countdown automatically
- I can also start the timer manually if location detection fails or I want to override it
- I can always see remaining time in the app and in a Live Activity
- When 8 hours are almost over / over, the app warns me

---

## Core Features

### 1. Workplace location setup
User can:
- Search for or pin their workplace on a map
- Save one workplace location
- Define a geofence radius (default 100 m, editable maybe 50–300 m)

Required behavior:
- App stores the workplace coordinates locally
- App registers geofencing for that workplace

### 2. Automatic timer start by location
When the user enters the saved workplace geofence:
- If there is no active work session, automatically start one
- Session length is 8 hours by default
- Save the session start date/time

Rules:
- Do not auto-start multiple sessions on repeated enter events
- If a session is already active, ignore new enter events
- Optional safeguard: auto-start only once per calendar day unless user resets

### 3. Manual timer start
User can manually start a work session from:
- Main screen button
- Optional widget / quick action later

Manual start should:
- Start an 8-hour countdown immediately
- Override waiting for location detection

### 4. Manual timer stop / reset
User can:
- Stop session early
- Reset current session
- Start a new session after ending previous one

### 5. Remaining time display
Main screen should clearly show:
- Time remaining (for example: `3h 42m left`)
- Session start time
- Expected finish time
- Current status:
  - Not started
  - Running
  - Finished / overtime

When overtime happens:
- Show how long user has stayed over 8 hours
- Example: `Overtime: 0h 27m`

### 6. Live Activity
When a work session is active:
- Start a Live Activity
- Show countdown / time remaining
- Support Lock Screen
- Support Dynamic Island on supported iPhones

Live Activity should show:
- App icon
- Status text like `Workday ends in`
- Remaining time
- End time

When session ends:
- Update Live Activity state to overtime or completed
- End the activity when user stops/resets session, or after a reasonable post-end period

### 7. Notifications
Local notifications:
- Optional notification when session starts
- 30 minutes before end
- 10 minutes before end
- At end of 8 hours
- Optional overtime reminder every 30 or 60 minutes

### 8. Persistence
Persist locally:
- Workplace coordinates
- Geofence radius
- Active session start date
- Expected end date
- Whether session was auto-started or manual
- Minimal session history if useful

Use local-only storage first:
- `UserDefaults` or lightweight persistence
- No backend required

---

## MVP Scope
Build this first:
- One workplace location
- One active session at a time
- 8-hour fixed timer
- Auto start on geofence enter
- Manual start/stop/reset
- Live Activity
- Local notifications
- Local persistence

Do **not** add yet:
- Multiple workplaces
- Cloud sync
- Login/account
- Weekly analytics
- Apple Watch app
- Complicated calendar integration

---

## Suggested Tech Stack
- **SwiftUI** for UI
- **Core Location** for location + geofencing
- **ActivityKit** for Live Activity
- **UserNotifications** for local notifications
- **MapKit** for picking workplace location
- **UserDefaults** or lightweight persistence layer for MVP
- App target + Widget Extension for Live Activity

Minimum iOS target suggestion:
- **iOS 17+** preferred for simpler modern APIs
- If needed, support iOS 16.1+ for Live Activity compatibility

---

## App Structure

### Suggested modules / files
- `App/`
  - `WorkBoundApp.swift`
- `Features/Home/`
  - `HomeView.swift`
  - `HomeViewModel.swift`
- `Features/Setup/`
  - `WorkplaceSetupView.swift`
  - `WorkplaceSetupViewModel.swift`
- `Services/`
  - `LocationManager.swift`
  - `WorkSessionManager.swift`
  - `LiveActivityManager.swift`
  - `NotificationManager.swift`
  - `PersistenceManager.swift`
- `Models/`
  - `Workplace.swift`
  - `WorkSession.swift`
  - `AppState.swift`
- `WidgetExtension/`
  - Live Activity attributes and UI

---

## Data Models

### Workplace
```swift
struct Workplace: Codable, Equatable {
    let latitude: Double
    let longitude: Double
    let radius: Double
    let name: String?
}
```

### WorkSession
```swift
struct WorkSession: Codable, Equatable {
    let id: UUID
    let startDate: Date
    let plannedEndDate: Date
    let source: SessionSource
    var endDate: Date?

    enum SessionSource: String, Codable {
        case automatic
        case manual
    }
}
```

### AppState
```swift
struct AppState: Codable, Equatable {
    var workplace: Workplace?
    var activeSession: WorkSession?
}
```

---

## UI Requirements

### Home screen
Show one clear, minimal screen:
- Big countdown text
- Start button if no session
- Stop / Reset if session active
- Workplace summary
- Button to edit workplace
- Status label (`At work`, `Not at work`, `Overtime`)

Example layout:
1. Header with app name
2. Large time remaining label
3. Start / Stop controls
4. Expected leave time
5. Workplace card
6. Small settings section

### Workplace setup screen
- Map with pin
- Search field using MapKit search
- Radius selector
- Save button

### Settings screen (simple)
- Notification toggles
- Warning times
- Fixed workday length (optional later)

---

## Behavior Details

### Session start logic
When session starts:
1. Save `startDate = now`
2. Compute `plannedEndDate = now + 8 hours`
3. Persist active session
4. Schedule notifications
5. Start Live Activity
6. Update UI immediately

### Session stop logic
When session stops:
1. Mark session ended
2. Remove or archive active session
3. Cancel pending notifications
4. End Live Activity
5. Update UI

### Geofence enter logic
When geofence enter event arrives:
- If no workplace saved → do nothing
- If active session exists → do nothing
- Else start automatic session

### App relaunch logic
On app launch:
- Reload saved workplace and session
- If session active and end date is in past, show overtime state
- Restore Live Activity if needed / sync state

---

## Live Activity Requirements

Create ActivityKit implementation with:

### Attributes
```swift
struct WorkTimerAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable {
        var startDate: Date
        var endDate: Date
        var isOvertime: Bool
    }

    var workplaceName: String?
}
```

### Live Activity UI goals
Lock Screen:
- Title: `Workday ends in`
- Countdown timer
- End time

Dynamic Island compact:
- Small remaining time display

Dynamic Island expanded:
- Remaining time
- End time
- Optional label like `Leave by 17:42`

### Live Activity updates
- Start on session start
- Update when overtime begins
- End on manual stop/reset

Note:
Use system timer text where possible for efficient countdown rendering.

---

## Permissions and Entitlements

App will need:

### Location
- When In Use authorization first
- Consider `Always` authorization only if truly necessary for reliable geofence behavior in background
- Explain clearly to the user why location is needed

Info.plist keys:
- `NSLocationWhenInUseUsageDescription`
- `NSLocationAlwaysAndWhenInUseUsageDescription` (if used)

### Notifications
- Request local notification permission

### Live Activities
- Enable ActivityKit / Live Activities capability
- Add Widget Extension target

---

## Implementation Plan

### Step 1 — Project setup
- Create a new SwiftUI iOS app
- Add Widget Extension with Live Activity support
- Set deployment target
- Add required capabilities and Info.plist permission strings

### Step 2 — Core models and persistence
- Create `Workplace`, `WorkSession`, `AppState`
- Add persistence service using `UserDefaults`
- Save/load state on app launch

### Step 3 — Work session engine
- Build `WorkSessionManager`
- Functions:
  - `startManualSession()`
  - `startAutomaticSession()`
  - `stopSession()`
  - `resetSession()`
  - `remainingTime(from:)`
  - `overtimeDuration(from:)`

### Step 4 — Location and geofencing
- Build `LocationManager`
- Request permissions
- Monitor region around workplace
- Handle enter events
- Call `WorkSessionManager.startAutomaticSession()`

### Step 5 — Home UI
- Show active / inactive states
- Show remaining time using a timer publisher or TimelineView
- Add start/stop/reset buttons

### Step 6 — Workplace setup UI
- Add map picker
- Search for location
- Save workplace and register geofence

### Step 7 — Notifications
- Build `NotificationManager`
- Schedule notifications based on session end time
- Cancel notifications on stop/reset

### Step 8 — Live Activity
- Create Activity attributes
- Build Lock Screen / Dynamic Island views
- Start/update/end Live Activity from `LiveActivityManager`
- Connect to session state

### Step 9 — Edge cases
Handle:
- App killed and reopened
- Entering geofence multiple times
- Location permission denied
- Notification permission denied
- Session already active
- Timezone changes / clock changes

### Step 10 — Polish
- Nice typography
- Haptics on start/stop
- Friendly copy and warning states
- App icon

---

## Suggested Architecture
Keep it simple.

Recommended:
- `ObservableObject` / `@StateObject` approach
- Service-based architecture
- Single source of truth in `WorkSessionManager`

Possible dependency flow:
- `HomeViewModel` depends on:
  - `WorkSessionManager`
  - `LocationManager`
  - `NotificationManager`
  - `LiveActivityManager`

Avoid overengineering for MVP.

---

## Edge Cases to Handle
- User starts manual timer before arriving at work
- User enters geofence while manual timer already runs
- User leaves and re-enters office during same day
- App is terminated when region event occurs
- User denies Always Location permission
- Live Activity unavailable on simulator / unsupported device
- Clock passes 8 hours while app is not active
- User changes workplace while timer is active

Recommended default:
- If session is active, changing workplace should not affect current session
- New workplace applies to future sessions only

---

## Testing Checklist

### Functional tests
- Save workplace successfully
- Start manual timer
- Auto-start on geofence enter
- Countdown updates correctly
- Overtime state appears after 8 hours
- Stop/reset works
- Relaunch restores state
- Notifications are scheduled/cancelled correctly
- Live Activity starts/updates/ends correctly

### Permission tests
- Location granted
- Location denied
- Notifications granted
- Notifications denied

### Device tests
- Test Live Activity on real device
- Test Dynamic Island on supported device
- Test geofence on real device if possible

---

## UX Tone
The app should feel:
- calm
- minimal
- supportive
- not guilt-inducing

Suggested copy examples:
- `You have 2h 14m left today`
- `Time to wrap up soon`
- `You've been here 18m over your goal`

---

## Naming Ideas
Pick a name that feels short, memorable, and connected to leaving work on time.

### Best options
1. **ClockOut**
   - Very clear
   - Directly connected to ending work
   - Clean and app-like

2. **WorkBound**
   - Means setting a boundary around work time
   - Slightly more unique
   - Good fit for the product goal

3. **EightLeft**
   - Refers to the 8-hour boundary
   - Distinctive and modern

4. **LeaveRight**
   - Friendly and positive
   - Encourages leaving at the right time

5. **ShiftDone**
   - Simple and easy to understand

6. **TimeToGo**
   - Very human and clear
   - Great for a personal app

### My strongest recommendation
**WorkBound**

Why:
- sounds modern
- unique enough for branding
- clearly reflects the purpose: setting boundaries around work time
- works well with minimal design

---

## Icon Ideas
Keep icon simple and readable at small size.

### Icon concept 1 — Best choice
**Clock + exit arrow**
- Rounded square background
- Minimal clock face
- Small arrow pointing outward / to the right
- Meaning: time + leaving on time

### Icon concept 2
**Office building + small timer ring**
- Suggests workplace presence
- Slightly more descriptive but more complex

### Icon concept 3
**Circle countdown with 8h marker**
- Minimal ring showing progress
- More abstract, very clean

### Icon concept 4
**Door outline + clock hand**
- Clever metaphor for leaving work

### Best recommendation
For **WorkBound**, use:
- **Icon:** minimal **clock with an outward arrow**
- Style: flat, clean, modern
- Avoid too much detail
- Make it readable in monochrome and color

Suggested color directions:
- Deep blue or indigo for focus/trust
- Soft orange accent for urgency
- Or dark background with bright timer accent

---

## What Cursor should generate first
Ask Cursor to implement in this order:

1. SwiftUI app skeleton
2. `WorkSessionManager`
3. Home screen with manual timer start/stop/reset
4. Local persistence
5. Workplace setup with MapKit
6. Geofencing with Core Location
7. Local notifications
8. Live Activity + Dynamic Island
9. Cleanup and polish

---

## Final Prompt to Cursor
Use this as the implementation brief:

> Build a SwiftUI iOS app called **WorkBound** that helps the user avoid staying at work longer than 8 hours. The app should let the user save one workplace location using MapKit, monitor that location with geofencing using Core Location, and automatically start an 8-hour work session when the user enters the workplace geofence. The user must also be able to manually start, stop, and reset the timer. The main screen should show the remaining time, start time, expected finish time, and overtime if the 8-hour limit is exceeded. Persist the active session and workplace locally using a lightweight persistence solution. Add local notifications for warnings before the 8-hour limit and when the limit is reached. Implement a Live Activity with Dynamic Island support using ActivityKit so the remaining time is always visible while a session is active. Keep the architecture simple, modern, and maintainable using SwiftUI and service-based managers.

---

## Nice-to-have Later
- Adjustable workday length (not just 8h)
- Weekly overtime summary
- Shortcuts / Siri integration
- Apple Watch companion app
- Widget for home screen
- Automatic stop when leaving workplace for long enough
- Break tracking

