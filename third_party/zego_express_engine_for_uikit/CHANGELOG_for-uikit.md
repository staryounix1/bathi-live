# Changelog

Internal fork revisions are recorded as `<upstream version>-uikit.<revision>`. For example, local changes based on Express 3.25.0 use `3.25.0-uikit.1`, then `3.25.0-uikit.2`; the first local revision based on Express 3.26.x starts at `3.26.x-uikit.1`. These labels are for tracking this fork only; they do not change the pub.dev package version or indicate a published release. List entries newest first, adding each new revision above older entries without rewriting them.

## 3.25.0+1-uikit.1

### Features

- Add iOS Swift Package Manager support while retaining CocoaPods support.
- Require iOS 11 or later for the Flutter plugin.

## 3.25.0-uikit.0

Base: Flutter Express Engine 3.25.0(https://pub.dev/packages/zego_express_engine/versions/3.25.0).

### Bugs

- Fixed iOS PlatformView canvas binding when the native `UIView` is created but Flutter's `onPlatformViewCreated` callback does not reliably reach Dart during PiP or view recreation.
  - Dart assigns each canvas a unique identity and registers it with iOS before creating the `UiKitView`.
  - The iOS factory uses the identity from `creationParams`, or consumes the pending registration when those parameters are missing, then records the identity-to-`viewID` and `viewID`-to-view mappings.
  - After registering the native view, iOS sends a fallback creation callback over a separate MethodChannel. The Flutter callback and native fallback converge in Dart and are deduplicated per canvas and `viewID`.
  - Creation requests are serialized so missing creation parameters cannot associate concurrent native views with the wrong canvas. Cancellation and compatibility fallback are retained for older native implementations.

### Diagnostics

- Added iOS PlatformView lifecycle and hierarchy logs for view creation, attachment, window, bounds, layout, and destruction. These logs observe state; they do not attach or move views and do not prove that video frames arrived.
- A Flutter post-frame callback only describes Flutter scheduling. It is not proof that the native `UIView` is attached to a `window`, has a non-zero size, or can display video.

### Files and tests

- Dart creation and callback coordination: `lib/src/impl/zego_express_platform_view_impl.dart`
- Canvas callback routing and deduplication: `lib/src/impl/zego_platform_view_callback_registry.dart`
- Plugin registration: `ios/Classes/ZegoExpressEnginePlugin.m`
- Native view mapping and fallback callback: `ios/Classes/internal/ZegoPlatformViewFactory.m`
- Native lifecycle diagnostics: `ios/Classes/internal/ZegoPlatformView.m`
- Callback registry/coordinator coverage: `test/zego_platform_view_callback_registry_test.dart`

## Merging future upstream versions

- Start a new entry for each upstream version and record its official tag/commit. Keep older entries unchanged; increment the UIKit revision for further local changes on the same upstream version.
- First check whether upstream already fixes the missing-callback behavior. If it does, validate that fix under view recreation before deciding whether the fallback is still needed; do not mechanically duplicate upstream behavior.
- Merge at the relevant PlatformView creation/destruction points instead of replacing whole files. Preserve upstream features and API changes, and port the Dart/iOS callback protocol as a pair: canvas identity registration, native view mapping, fallback notification, Dart deduplication, and cancellation/cleanup.
- Recheck creation parameters being absent, concurrent creation, canvas recreation, duplicate or delayed callbacks, and create/destroy races. Keep channel contract changes synchronized between Dart and iOS.
- Run the focused tests and Dart checks, build iOS, and verify on a physical device: ordinary preview, PiP preview, view recreation, room enter/exit, and remote playback. Confirm both the Dart render tree and native view hierarchy; neither alone proves video is visible.
- Add a new version entry describing the upstream base, the local changes actually retained or removed, conflict decisions, and verification results. Keep the official Express release notes in `CHANGELOG.md`.
