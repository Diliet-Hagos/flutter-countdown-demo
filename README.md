# Flutter Resend Countdown Demo

A small Material 3 Flutter app demonstrating a reusable resend-code countdown.
The button disables during a cooldown and becomes available again at its deadline.
This is a UI sample: it sends no SMS and does not verify real codes.

## Run

Requires Flutter with Dart 3.6 or newer and Chrome:

```sh
flutter pub get
flutter run -d chrome
```

Only the web runner is included to keep this sample compact. The Dart widgets
use standard Flutter APIs. To add Android/iOS scaffolding locally, use
`flutter create --platforms=android,ios .`, then run on a configured device.
Native device execution has not been verified for this sample.

## Test

```sh
flutter analyze
flutter test
```

## How it works

- `lib/countdown_controller.dart`: a ChangeNotifier tracks a fixed deadline.
  Timer ticks refresh the display instead of subtracting one second blindly.
- `lib/resend_demo.dart`: observes app lifecycle changes and refreshes on resume.
  It owns and disposes its controller, so timers do not outlive the widget.
- `lib/main.dart`: the standalone Material 3 demonstration.
- `test/countdown_test.dart`: tests deadlines, delayed ticks, button behavior,
  timer cleanup, and invalid durations.

The clock can be injected for deterministic tests. An actual verification
feature must enforce request limits on the server; a client countdown alone is
not a security control. The cooldown resets if the app restarts.

## Development

An original portfolio sample developed with AI coding assistance for code,
tests, and documentation. No company source code, credentials, or data are used.
