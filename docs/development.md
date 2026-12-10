# Development

## Package layout

The Swift package separates the application interface in `Sources/Faaloo` from the shared data model and local persistence in `Sources/FaalooCore`. The `Darwin` and `Android` directories contain the platform projects; `Tests/FaalooCoreTests` contains the package tests.

The package uses Swift 6.4 and [Skip](https://skip.dev/), and declares iOS 27 and macOS 27 as its Apple deployment targets.

## Builds

The [build workflow](../.github/workflows/build.yml) exports an unsigned iOS IPA and an Android APK. Android release signing depends on the repository's signing configuration. Package and application identifiers remain unchanged.

The present application contains navigation and local item storage. It does not yet contain the Malagasy learning interfaces.
