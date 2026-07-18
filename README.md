---

## COBSCCOM251P-015

---
# PlayHub — iOS Game App
### Built with SwiftUI · iOS 17+ · Xcode 15+

---

## Table of Contents
1. [App Overview](#app-overview)
2. [Folder Structure](#folder-structure)
3. [Core Game Features](#core-game-features)
4. [Extra Features](#extra-features)
5. [Technical Features](#technical-features)
6. [Reflection](#reflection)

---

## App Overview

PlayHub is a multi-game iOS arcade app featuring three mini-games — Tap Frenzy, Grid Flash (Light It Up), and Quiz Brain (Quiz Rush) — wrapped in a polished tab-based shell with stats tracking, live map history, daily challenges, notifications, and social sharing.

---

## Folder Structure

```
PlayHubApp/
│
├── PlayHubApp.swift                  ← App entry point (@main)
│
├── Models/
│   ├── GameMode.swift                ← GameMode enum, LevelConfig, GridTile, TapButton, AnswerState, QuizRound
│   ├── GameSession.swift             ← Codable session model (score, date, location, duration)
│   └── TriviaQuestion.swift          ← API response models + HTML entity decoder
│
├── ViewModels/
│   ├── TapFrenzyVM.swift             ← All Tap Frenzy game logic (timer, button spawn, scoring)
│   ├── LightItUpVM.swift             ← Grid Flash game logic (tile spawn, level progression)
│   ├── QuizRushVM.swift              ← Quiz Brain logic (fetch, answer, streak, bonus)
│   └── StatsVM.swift                 ← Stats calculations (best score, total time, recent sessions)
│
├── Services/
│   ├── TriviaAPI.swift               ← Open Trivia DB API fetch + error handling
│   ├── NotificationService.swift     ← Local notification scheduling/cancellation
│   └── LocationService.swift         ← CoreLocation wrapper, provides last GPS coordinate
│
└── Views/
    ├── Tabs/
    │   ├── HomeTab.swift             ← Home screen with 3 game tiles + bell + trophy buttons
    │   ├── StatsTab.swift            ← Stats dashboard (overview, chart, bests, recent)
    │   ├── MapTab.swift              ← MapKit session pins view
    │   └── SettingsTab.swift         ← Notifications, time picker, reset stats
    │
    ├── Games/
    │   ├── TapFrenzyView.swift       ← Tap Frenzy game UI
    │   ├── LightItUpView.swift       ← Grid Flash game UI
    │   └── QuizRushView.swift        ← Quiz Brain game UI
    │
    └── Shared/
        ├── ResultView.swift          ← Shared game-over result card
        └── ScoreBadge.swift          ← Reusable score/trophy badge component
```

---

## Core Game Features

### 1. Tap Frenzy
- Tap the green button before it moves away to score points
- Button moves to a random safe position every second and on every tap
- Button shrinks as time runs out — gets harder as game progresses
- Game starts as single button — randomly splits into two buttons mid-game
- Red button (larger) deducts a point when tapped accidentally
- Green button (smaller) earns a point
- Tap anywhere on the screen to start the game
- Encourage popup messages appear on each successful tap (Great! Super! Excellent! etc.)
- 20-second countdown timer — turns red in the final 5 seconds
- High score persisted across sessions using `@AppStorage`
- New High Score banner shown on game over if record is beaten
- Score visible in HUD bar alongside best score during play
- Game over overlay with final score, best score display and Play Again button

### 2. Grid Flash (Light It Up)
- Grid of dark tiles — tiles randomly light up blue one by one
- Tap a lit tile before it goes dark to earn a point
- Tiles auto-extinguish after a set duration — missing counts as a miss
- 4 progressive levels with increasing difficulty:
  - Level 1 → 3×3 grid, 10s, tiles fade in 2.4s, max 2 lit at once
  - Level 2 → 4×4 grid, 15s, tiles fade in 1.8s, max 3 lit at once
  - Level 3 → 5×5 grid, 20s, tiles fade in 1.3s, max 4 lit at once
  - Level 4 → 6×6 grid, 25s, tiles fade in 0.9s, max 5 lit at once
- Two game modes: Classic (survive all 4 levels) and Time Attack (pick any level)
- Lit tiles pulse with animated blue glow
- Hit and miss feedback flash messages during play
- Accuracy-based level progression in Classic mode
- Level complete screen with session stats before advancing
- High score saved per game mode using `@AppStorage`
- New High Score banner on completion

### 3. Quiz Brain (Quiz Rush)
- 10 questions fetched live from Open Trivia DB API per session
- Each question has 4 shuffled multiple-choice answers
- Answers shuffled once at round creation — never reshuffled mid-display
- Correct answer always revealed after tapping (green ✓ / red ✗)
- Difficulty badge per question (Easy / Medium / Hard)
- Category shown above each question
- 10-dot progress indicator in HUD tracking all questions
- Streak counter — consecutive correct answers tracked
- Bonus points system:
  - 3-streak → +5 bonus points
  - 5-streak → +10 bonus points
  - Every 5 after → +15 bonus points
- Streak resets to zero on a wrong answer
- Bonus banner animates in and auto-dismisses
- Result screen shows: final score, correct/total, best streak, all-time best
- Performance comment based on accuracy percentage
- High score persisted with `@AppStorage`

---

## Extra Features

### Home Screen
- TAPVERSE branded home screen with animated gradient title
- Three glassmorphic game tiles — each showing tag, icon, stats and play cue
- Best score trophy badge visible on each tile (hidden if no score yet)
- Bell button (top-left) opens Daily Challenges sheet
- Trophy button (top-right) navigates to High Score leaderboard
- Toolbar buttons use native `NavigationStack` toolbar — no overlap or hardcoded padding

### High Score Leaderboard
- Dedicated High Score page accessible from home toolbar
- Visual podium showing all 3 games ranked by best score (🥇 🥈 🥉)
- Score cards per game with icon, rank medal, total plays, best score
- Per-game Reset button with confirmation alert (only visible when score exists)
- Reset All Scores button at the bottom with destructive confirmation
- Scores update live via `@AppStorage` — no manual reload needed

### Stats Dashboard
- 4 overview tiles: Total Sessions, Total Play Time, All-Time Best, Game Modes count
- Horizontal animated bar chart comparing best score across all 3 games
- Personal bests section: best score, total plays, total time per game
- Recent sessions list showing last 10 games with name, date, score, duration
- Empty state shown when no sessions exist yet
- All data read live from `SessionStore`

### Session Map (MapKit + CoreLocation)
- Full-screen MapKit map showing a coloured pin for every completed game session
- Pin colour matches game mode (blue = Tap Frenzy, cyan = Grid Flash, purple = Quiz Brain)
- Each pin displays the session score inside it
- Tap any pin to open a detail card showing: game name, score, duration, date
- Auto-zooms to the latest pin on screen appear (street-level zoom: span 0.012)
- Auto-zooms and highlights latest pin whenever a new session is saved (`onChange`)
- Latest pin auto-selected after zoom so detail card appears without user tapping
- Legend bar showing colour key and total pin count
- Empty state card when no sessions exist yet
- Location recorded via `LocationService` (CoreLocation singleton)

### Daily Challenges
- Bell button on Home tab opens a bottom sheet of daily challenges
- One challenge generated per game per day
- Challenges are deterministic from today's date — same all day, changes at midnight
- Each challenge shows the game, goal, and description
- Tapping a challenge card navigates directly into that game
- Sheet dismisses automatically on game navigation

### Notifications
- Daily challenge local notifications via `UNUserNotificationCenter`
- Toggle in Settings to enable/disable notifications
- Permission request flow with graceful denial handling
- Time picker in Settings to choose when the daily reminder fires
- Notification rescheduled automatically when time is changed
- Notification cancelled cleanly when toggled off
- Persistent notification state using `@AppStorage`

### Settings Page
- Notification toggle with iOS permission request
- Permission-denied error message with guidance to iOS Settings
- Time picker for daily challenge reminder time
- Saved sessions count shown (data transparency)
- Reset All Stats button:
  - Clears all game sessions from `SessionStore`
  - Clears all high scores from `UserDefaults`
  - Uses `confirmationDialog` (iOS native destructive dialog)
  - Confirmed with a success alert
- App info section: App name, version, game modes count

### Score Sharing
- Share button on every game's result screen
- Uses native iOS `ShareLink` — works with iMessage, WhatsApp, Instagram, AirDrop, copy
- Personalised share messages per game:
  - Tap Frenzy: "I scored X points in Tap Frenzy! 🎯 Can you beat me? #PlayHub"
  - Grid Flash: "I scored X points in Grid Flash! ⚡ Level Y reached! #PlayHub"
  - Quiz Brain: "I scored X points in Quiz Brain! 🧠 Got X/10 correct! #PlayHub"

### Navigation & Tab Bar
- `MainTabView` with 4 tabs: Home, Stats, Map, Settings
- Custom dark tab bar styling via `UITabBarAppearance`
- Active tab highlighted in cyan, inactive in muted white
- Tab bar automatically hides when entering any game (`.toolbar(.hidden, for: .tabBar)`)
- Tab bar reappears when navigating back to Home
- Bell button only visible on Home tab — hidden on all other tabs
- `NavigationStack` in every tab for deep-link-safe navigation

### UI & Design System
- Consistent dark space background across all screens (deep navy + neon blob atmosphere)
- Glassmorphism card style using `.ultraThinMaterial` + gradient border stroke + shadow
- Press-scale button animation on all interactive elements (spring physics)
- Gradient typography throughout (cyan/purple, yellow/orange)
- Animated transitions: spring, scale+opacity, asymmetric insertion/removal
- All screens use `.preferredColorScheme(.dark)`
- Toolbar background hidden for seamless background bleed

---

## Technical Features

- **SwiftUI** — entire UI built declaratively with SwiftUI views and modifiers
- **`@AppStorage`** — high scores and settings persisted in `UserDefaults` automatically
- **`@Observable` macro** — used in `QuizService` (iOS 17+), replacing `ObservableObject`/`@Published`
- **`async/await`** — `TriviaAPI.fetchRounds()` uses Swift concurrency for network calls
- **`SessionStore` singleton** — central `ObservableObject` persisting sessions as JSON in `UserDefaults`
- **CoreLocation** — `LocationService` records GPS coordinate at game end for map pins
- **MapKit** — `Map` view with custom `MapAnnotation` per session, `MKCoordinateRegion` zoom control
- **`UNUserNotificationCenter`** — local notifications with `UNCalendarNotificationTrigger` for daily repeat
- **`ShareLink`** — native iOS share sheet integration (no third-party dependencies)
- **`Combine`** — `Timer.publish` used for countdown timers in Tap Frenzy and Grid Flash
- **`AnyCancellable`** — tile and countdown timers managed with cancellable subscriptions in Grid Flash
- **JSON decoding** — `Codable` + `JSONDecoder` / `JSONEncoder` for session persistence and API parsing
- **HTML entity decoding** — custom `String` extension decodes 20 HTML entities from trivia API
- **`Equatable` conformance** — manually implemented on `LoadState` enum (associated values) for `onChange`
- **`NavigationStack`** — modern navigation used in every tab (replaces deprecated `NavigationView`)
- **`confirmationDialog`** — native destructive confirmation for reset actions
- **`presentationDetents`** — half/full sheet for daily challenge using `.medium` and `.large`
- **MVVM architecture** — ViewModels in `ViewModels/` folder own all logic, views are purely reactive
- **Clean folder structure** — Models / ViewModels / Services / Views (Tabs, Games, Shared) separation

---

## Reflection

### What Went Well

Building PlayHub was a genuine learning journey from the ground up in SwiftUI. The decision to separate `SessionStore`, `LocationService`, and `NotificationService` as singletons paid off early and proved invaluable — each service could be wired into any view with a single line, and adding new game modes later required no structural changes. `SessionStore.shared.saveSession()` became the one consistent contract between every game and the rest of the app.

Using `@AppStorage` for high scores was the right call. It required zero boilerplate, persisted automatically across launches, and meant that `HomeView` tiles, `HighScoreView`, and in-game HUDs all stayed in sync without any manual refresh logic. Every time a player beats their record, every part of the app that displays it simply updates.

The `@Observable` macro is something I am particularly proud of choosing for `QuizService`. Early drafts used `ObservableObject` with `@Published`, which required a Combine import that was causing a compiler error chain — `ObservableObject` conformance failing, `@Published` unavailable, and the view not updating. Switching to `@Observable` eliminated all three issues at once and made the service significantly cleaner and easier to reason about.

Defining the glassmorphism design system as reusable `ViewModifier` extensions (`GlassCard`, `GlassPanel`, `QuizGlassModifier`) meant that every new screen automatically inherited the same visual language. Adding the Stats tab, Settings tab, and High Score page later required no design decisions — the components were already there.

Integrating `ShareLink` for score sharing was far smoother than expected. The native API handled every platform — iMessage, WhatsApp, Instagram, AirDrop — with no third-party dependency, and adding a personalised message per game gave each share a context that felt natural rather than generic.

### Challenges Faced

The `@MainActor` and concurrency model was the steepest learning curve. Placing `@MainActor` on the `QuizService` class caused a Swift compiler error because the actor isolation conflicted with `ObservableObject`'s internal publisher synthesis. The solution went through two stages — first moving `@MainActor` to only the `fetchQuestions()` method, then fully resolving it by switching to `@Observable` which has no such conflict.

Cross-state communication between the quiz load state and the view was tricky. `onChange(of:)` requires the watched value to conform to `Equatable`, but `LoadState` had associated values — `.loaded([QuizRound])` and `.failed(String)` — which Swift cannot auto-synthesise `==` for. Writing a custom `static func ==` that compares cases by identity and content solved this cleanly without losing type safety.

The notification bell overlapping content was an alignment problem that exposed a broader layout mistake. The original implementation placed the bell as a floating `ZStack` overlay in `MainTabView` with a hardcoded `.padding(.top, 58)`, which broke on different device sizes and overlapped game content. The correct fix was to pass a `@Binding<Bool>` into `HomeView` and place the bell inside the native `NavigationStack` toolbar using `ToolbarItem(placement: .topBarLeading)`, which SwiftUI positions correctly on every device automatically.

The tab bar staying visible inside games was non-obvious. SwiftUI does not automatically hide the tab bar when pushing a view onto a `NavigationStack` that lives inside a `TabView`. The fix — adding `.toolbar(.hidden, for: .tabBar)` to each game view's root — was simple once discovered, but required understanding that the modifier must live on the pushed destination view, not on the `NavigationLink` itself.

The Open Trivia DB integration surfaced several edge cases that are easy to miss. Questions are returned with HTML entity encoding (`&amp;`, `&#039;`, `&ldquo;`, etc.) that displayed as raw strings without decoding. A custom `String.htmlDecoded` extension covering 20 common entities was added to `TriviaQuestion`, and the API's `response_code` field required individual handling for rate limiting (code 5) and no-results (code 1) rather than treating all non-zero codes the same.

The map auto-zoom was a two-part problem. The initial `onAppear` zoom ran once with a span of `0.5` — wide enough that the pin was a tiny dot. Tightening the span to `0.012` brought it to street level, but new sessions added during a session still did not trigger a re-zoom. Adding `onChange(of: store.sessions.count)` solved the second part, and a delayed auto-select after zoom meant the detail card opened automatically without the user needing to find and tap the pin.

### What I Would Do Differently

- **Complete the MVVM migration** — `TapFrenzyVM` was extracted during refactoring but `LightItUpVM`, `QuizRushVM`, and `StatsVM` remain as logic mixed inside views. Completing this would make every view a pure layout layer with zero business logic and greatly improve testability.

- **Use `SwiftData` instead of `UserDefaults` for sessions** — Storing an array of `Codable` structs in `UserDefaults` works at this scale, but a proper `SwiftData` model store would give free iCloud sync via CloudKit, safer schema migrations, and proper querying without manual JSON encoding.

- **Add unit tests for ViewModels** — The score calculation, streak logic, tile spawn rules, and answer validation are all deterministic functions that are ideal for unit testing. No test target was set up due to time constraints, but `XCTestCase` coverage of these functions would have caught several bugs earlier.

- **Implement an offline trivia cache** — Currently if there is no internet connection, Quiz Brain shows an error screen. Bundling a fallback set of questions or caching the last successful API response in `UserDefaults` would allow the game to be played in low-connectivity environments.

- **Extract colour tokens into an Asset Catalog** — Colours are defined inline throughout the codebase using `Color(red:green:blue:)` values. A named colour asset catalog would make theme changes a single-point edit and support dynamic light/dark mode switching if that were added later.

- **Animated onboarding** — a first-launch walkthrough explaining each game mode would improve new user experience, especially for Grid Flash which has a less obvious mechanic.

- **Leaderboard (Game Center)** — integrating Apple Game Center `GKLeaderboard` would let players compare scores globally, adding a competitive dimension to all three games.
