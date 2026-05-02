<div align="center">

# Blackjack

A casino-style Blackjack card game built with Flutter.
Single-player against the dealer with persistent chip balance,
3D card flip animations, sound effects, and hand splitting.

[![Flutter](https://img.shields.io/badge/Flutter-3.10-02569B?logo=flutter)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.0-0175C2?logo=dart)](https://dart.dev)
[![iOS](https://img.shields.io/badge/iOS-supported-000000?logo=apple)](https://developer.apple.com/ios/)

<img src="screenshots/menu.png" width="280"> <img src="screenshots/gameplay.png" width="280">

</div>

---

## Features

- **Real Blackjack rules** — proper deck, dealer hits to 17, ace handling, 3:2 blackjack payout
- **Hand splitting** — split any pair into two hands and play them independently
- **Persistent chips** — balance and stats saved between app launches via `HydratedCubit`
- **Custom animations** — 3D card flip, slide-in dealing, elastic result pop-in, animated chip counter
- **Sound effects** — chip drop, card flip, win, and lose sounds
- **Cascade card layout** — cards overlap like a real hand to fit any number on screen
- **Edge case handling** — out-of-chips refill, deck reshuffle when low, turn enforcement

---

## Tech Stack

| Layer | Tech |
|---|---|
| Framework | Flutter (Dart) |
| State Management | BLoC pattern (`flutter_bloc`) — three Cubits for game, chips, sound |
| Persistence | `hydrated_bloc` + `path_provider` (JSON to disk) |
| Audio | `just_audio` for sound effects |
| Animations | `TweenAnimationBuilder`, `AnimationController`, `AnimatedSwitcher`, `AnimatedContainer`, `Matrix4` 3D transforms |
| Icon Generation | `flutter_launcher_icons` |
| Platform | iOS, macOS, Android (built and tested on iOS Simulator) |

---

## Architecture

```
lib/
├── main.dart           # App shell, HydratedBloc storage setup
├── menu_page.dart      # Main menu - icon, chip count, play button
├── game_page.dart      # Game UI - cards, hands, action buttons
├── card_widget.dart    # Card display with 3D flip animation
├── game_state.dart     # GameCubit, GameState, PlayingCard
├── chips_state.dart    # HydratedCubit for persistent chip balance
└── sound_state.dart    # SoundCubit for audio playback
```

Three independent cubits, each with one responsibility. UI files only consume cubits via `BlocProvider` — no game logic in widgets.

---

## Game Rules Implemented

- Standard 52-card shuffled deck (rebuilds when below 15 cards)
- Aces count as 11 or 1 (auto-converts to avoid bust)
- Dealer hits until 17 or higher
- Blackjack pays 3:2 (only on initial 2-card deal)
- **Splitting:** any matching pair, max 2 hands per round
  - Splitting Aces only deals one extra card per hand (real casino rule)
  - 21 after splitting counts as a regular 21, not a blackjack
- Dealer doesn't play if all player hands have busted

---

## Running Locally

**Requirements:** Flutter 3.10+, Xcode (for iOS), an iOS simulator or device

```bash
git clone https://github.com/bryanrg22/blackjack.git
cd blackjack
flutter pub get
dart run flutter_launcher_icons
flutter run
```

Pick a device (iOS simulator recommended) when prompted.

---

## Project Context

Built as the final project for **TAC-368: Cross Platform App Development** at USC. The project demonstrates concepts covered throughout the course — Cubit-based state management, persistent storage, navigation between routes, asset loading, sound playback, animations, and iOS deployment.

---

## Author

**Bryan Ramirez-Gonzalez**

[GitHub](https://github.com/bryanrg22)
