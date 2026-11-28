# Tap Games — Tutorial 2: Light It Up

SwiftUI app with two game modes, picked from a Home screen.

- **Tap Frenzy** — Tutorial 1, unchanged.
- **Light It Up** — cards appear, one lights up, tap it before it goes dark.

## Light It Up rules

- Tap any card to start.
- Tap the lit card in time → +1.
- Wrong card, or the lit card goes dark → lose a life. 3 lives per round.
- The round ends when time runs out or you're out of lives.

## Levels (60-second round)

| Level | Time   | Cards | Lit window | Glow   |
|-------|--------|-------|------------|--------|
| L1    | 0–15s  | 3     | 1.20s      | cyan   |
| L2    | 15–30s | 4     | 0.90s      | yellow |
| L3    | 30–45s | 6     | 0.70s      | orange |
| L4    | 45–60s | 9     | 0.55s      | white  |

The level goes up every quarter of the round, so 30s and 90s rounds scale the same way.

## Files

| File | What it does |
|------|--------------|
| `TapFrenzyApp.swift` | App entry, opens `HomeView` |
| `HomeView.swift` | `NavigationStack`, two mode buttons, best score per mode |
| `SettingsView.swift` | Settings sheet: round length 30 / 60 / 90s (`@AppStorage`) |
| `ContentView.swift` | Tap Frenzy (Tutorial 1) |
| `LightItUpView.swift` | Light It Up game: `LazyVGrid`, `Timer.publish`, lives, high score |
| `Card.swift` | `Card` — `id` + `isLit`, `Identifiable` |
| `Level.swift` | `Level` enum — `gridCount`, `litWindow`, glow colour |

## Saved with @AppStorage

- `highScore` — Tap Frenzy best
- `lightItUpHighScore` — Light It Up best
- `roundLength` — Light It Up round length

## Stretch goals done

- Distinct glow colour per level
- Lives instead of a penalty
- "Level 2!" flash on level change
- Round-length setting
