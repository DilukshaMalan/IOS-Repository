# PlayHub — iOS Game App
### Built with SwiftUI · iOS 17+ · Xcode 15+

---

## COBSCCOM251P-015

---

## App Overview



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
- Game over overlay with final score, best score display ,Share score and Play Again button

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


## Reflection

### What went well

- **Architecture decisions paid off early** — separating `SessionStore`, `LocationService`, and `NotificationService` as singletons made wiring them into multiple views very clean. Adding a new game only requires calling `SessionStore.shared.saveSession()` in one place.

- **`@AppStorage` for high scores was the right call** — it required zero boilerplate, persists automatically, and updates `HomeView` tiles, `HighScoreView`, and in-game HUDs all simultaneously with no manual refresh needed.

- **`@Observable` macro simplified Quiz networking** — switching from `ObservableObject` + `@Published` to `@Observable` eliminated the Combine import dependency that was causing compiler errors and made the `QuizService` much cleaner.

- **Glassmorphism design system scaled well** — defining glass card styles as `ViewModifier` extensions (`GlassCard`, `GlassPanel`, `QuizGlassModifier`) meant all screens stayed visually consistent without duplicating code.

- **`ShareLink` was effortless** — native iOS sharing required no third-party library, handled all platforms (iMessage, Instagram, AirDrop, etc.) automatically, and the custom message per game made it feel personalised.

### Challenges faced

- **`@MainActor` + `ObservableObject` conflict** — placing `@MainActor` on the `QuizService` class caused a Swift compiler error because the actor isolation conflicted with `ObservableObject`'s publisher synthesis. This was resolved by moving `@MainActor` to only the `fetchQuestions()` method, and later fully resolved by switching to the `@Observable` macro.

- **`LoadState` enum `onChange` error** — `onChange(of:)` requires the watched value to be `Equatable`. Because `LoadState` had associated values (`.loaded([QuizRound])`, `.failed(String)`), Swift couldn't auto-synthesise `==`. Writing a custom `static func ==` implementation solved this cleanly.

- **Notification bell overlapping content** — the original implementation placed the bell as a floating `ZStack` overlay in `MainTabView` with hardcoded `.padding(.top, 58)`. This overlapped game content on different screen sizes. The fix was to pass a `@Binding<Bool>` into `HomeView` and place the bell in the native `NavigationStack` toolbar using `ToolbarItem(placement: .topBarLeading)`.

- **Tab bar visible inside games** — games are pushed via `NavigationLink` inside a `NavigationStack` inside a `TabView`. SwiftUI does not hide the tab bar automatically on push. Adding `.toolbar(.hidden, for: .tabBar)` to each game view root fixed this cleanly.

- **Map auto-zoom for new pins** — the initial `onAppear` zoom only ran once and used a span of `0.5` (too wide to see the pin clearly). The fix required both tightening the span to `0.012` (street level) and adding `onChange(of: store.sessions.count)` to re-zoom whenever a new session is saved, plus a delayed auto-select so the detail card opens without the user tapping.

- **HTML entities in quiz questions** — the Open Trivia DB API returns questions with HTML-encoded characters (`&amp;`, `&#039;`, `&ldquo;`, etc.). Without decoding, these displayed as raw strings. A custom `String.htmlDecoded` extension handling 20 common entities was added to `TriviaQuestion`.

- **TapFrenzy "tap anywhere" not working** — the start prompt instructed users to "tap anywhere" but only the button itself triggered game start. The `ZStack` had `.contentShape(Rectangle())` but no `.onTapGesture`. Adding the gesture handler on the play area ZStack fixed the inconsistency.

### What I would improve with more time

- **Full MVVM migration** — ViewModels were created for Tap Frenzy (`TapFrenzyVM`) during refactoring but `LightItUpVM`, `QuizRushVM`, and `StatsVM` were planned but not fully migrated. Completing this would make each view a pure layout layer with zero business logic.

- **Offline quiz cache** — currently if there is no internet, the quiz shows an error. Caching the last fetched question set in `UserDefaults` would allow the game to run offline.

- **Unit tests** — game logic functions (`selectAnswer`, `tickGame`, `endLevel`, `zoomToLatestPin`) are good candidates for unit tests. Writing `XCTestCase` tests for the ViewModels would improve confidence in score calculations and streak logic.

- **Haptic feedback** — adding `UIImpactFeedbackGenerator` on correct taps, button spawns and game over would make the game feel significantly more physical and satisfying.

- **iCloud sync** — replacing `UserDefaults` with `NSUbiquitousKeyValueStore` or CloudKit would let high scores and session history sync across a player's iPhone and iPad.

- **Animated onboarding** — a first-launch walkthrough explaining each game mode would improve new user experience, especially for Grid Flash which has a less obvious mechanic.

- **Leaderboard (Game Center)** — integrating Apple Game Center `GKLeaderboard` would let players compare scores globally, adding a competitive dimension to all three games.
