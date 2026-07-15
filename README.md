# 20-20-20

A native macOS menu-bar utility for the 20-20-20 eye-rest rule. It starts a
20-minute focus session, displays a 20-second break overlay, and repeats.

## Run locally

1. Open `TwentyTwentyTwenty.xcodeproj` in Xcode.
2. Select the `TwentyTwentyTwenty` scheme and **My Mac** destination.
3. Press **Command-R**.
4. Allow notifications when macOS asks.

The app intentionally has no Dock icon. Use the eye and countdown in the menu
bar to pause, restart, take a break, open Settings, or quit.

For realistic launch-at-login testing, copy the built app to `/Applications`,
launch it there, and enable **Launch 20-20-20 at login** in Settings.

## Test

Run the `TwentyTwentyTwentyTests` target in Xcode, or use:

```sh
xcodebuild \
  -project TwentyTwentyTwenty.xcodeproj \
  -scheme TwentyTwentyTwenty \
  -destination 'platform=macOS' \
  test
```

Timing defaults are 20 minutes of focus and 20 seconds of rest. Both are
editable in Settings; changes take effect on the next session.
