# SDK compatibility

## Published package

The published 1.0.2 release uses Dart `>=2.18.0 <3.0.0`. Dart pub already
allows null-safe packages with lower bounds at or above 2.12 to resolve on
Dart 3 even with this historical upper bound. This package is not necessarily
blocked from installing on Dart 3.

The [pub.dev analysis for 1.0.2](https://pub.dev/packages/transitioned_indexed_stack/score)
reported support for the latest stable Dart and Flutter SDKs in its December
2026 analysis (Flutter 3.50.3/Dart 3.14.3). It also reported deprecation
diagnostics for the in-framework Material/Cupertino libraries. This is
published-version static-analysis evidence, not a runtime test of this branch.

## Repository compatibility target

- Dart: `>=2.18.0 <4.0.0` (make Dart 3 resolution explicit, retain Dart 2.18).
- Flutter: `>=3.3.0` (Flutter 3.3 is the Flutter release that includes Dart
  2.18). The old Flutter 1.17 bound could not meet the Dart 2.18 minimum.
- No Dart 4 compatibility claim. The Dart 4 migration guide requires the
  package's lower SDK bound to be at least 3.0. A future switch to a Dart 3
  minimum and language version would intentionally drop Dart 2 support
  and should be considered as a separate compatibility change.
- The core library uses style-neutral `package:flutter/widgets.dart` instead
  of the in-framework design systems deprecated in Flutter 3.50. Consumers
  can continue using their preferred Material, Cupertino, or custom design
  system. No new runtime dependencies are needed.

The existing example uses the classic Material UI API to remain runnable on
the minimum Flutter release. It is not the core library's dependency contract.

## Validate before a release

The SDK compatibility workflow tests the proposed minimum (Flutter 3.3.0)
and the current pinned stable baseline (Flutter 3.50.3). It exercises every
existing public stack constructor and index switching/state retention.

Run the same checks on both Flutter versions locally:

```sh
flutter --version
flutter pub get
flutter analyze --no-fatal-infos lib
flutter analyze --no-fatal-infos test
flutter test
(cd example && flutter pub get)
```

If either environment fails, investigate and narrow the supported range or
fix the source before publishing. A version number, release and package
publication are intentionally outside this compatibility change.

References:
- [Dart 3 migration / backwards compatibility](https://dart.dev/resources/dart-3-migration)
- [Flutter release archive and Dart versions](https://docs.flutter.dev/release/archive-whats-new)
- [Flutter design-library migration](https://docs.flutter.dev/release/breaking-changes/material-ui-and-cupertino-ui)
- [Dart 4 migration preparation](https://dart.dev/resources/dart-4-migration)
