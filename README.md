# SpinBird

SpinBird is a watch-only SwiftUI arcade game inspired by Flappy Bird. The player keeps a small bird moving through scrolling pipes using taps and the Apple Watch Digital Crown.

<img src="Preview/preview.png" width="240">

## Features

- Watch-only SwiftUI app
- Canvas-based game rendering
- Tap-to-flap input
- Digital Crown speed control
- Bird physics with gravity, velocity, and flap impulse
- Pipe generation, scrolling, scoring, and collision detection
- Game over and tap-to-restart flow
- Haptic feedback for score, collision, and game over
- Simple built-in themes and bird skins
- Local high score persistence with `UserDefaults`
- No external dependencies

## Requirements

- Xcode with watchOS simulator support
- watchOS 10.0 or newer target
- Apple Watch simulator or a paired physical Apple Watch

## Run

1. Open `SpinBird.xcodeproj` in Xcode.
2. Select the `SpinBirdWatch` scheme.
3. Choose an Apple Watch simulator or paired Apple Watch.
4. Build and run.

## Controls

- Tap the screen to flap.
- Rotate the Digital Crown to change game speed.
- Tap after game over to restart.

## Notes

SpinBird is currently watch-only. It does not include an iPhone companion app, WatchConnectivity sync, Game Center, purchases, ads, complications, or online leaderboards.
