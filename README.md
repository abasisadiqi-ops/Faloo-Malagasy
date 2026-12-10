# Faʿloo Malagasy

A cross-platform application under development for Malagasy language learning. The current repository contains the Swift and Skip application scaffold for iOS and Android. The learning interface and linguistic content have not yet been implemented in the source files examined for this revision.

## Repository layout

| Path | Contents |
| --- | --- |
| [Sources/Faaloo](Sources/Faaloo/) | Application entry point and SwiftUI views |
| [Sources/FaalooCore](Sources/FaalooCore/) | Shared model and local persistence |
| [Darwin](Darwin/) | Apple platform project |
| [Android](Android/) | Android platform project |
| [Tests](Tests/) | Swift package tests |

## Development

The package uses Swift 6.4 and [Skip](https://skip.dev/). The declared Apple deployment targets are iOS 27 and macOS 27. The Android export is configured in the existing platform project.

The [build workflow](.github/workflows/build.yml) exports an iOS IPA and Android APK. The iOS artefact is unsigned; Android signing depends on the existing release configuration. Builds and installation have not been independently tested for this documentation revision.

## Linguistic content

Future learning materials should identify their source, language variety and editorial status. A generated or normalised example is not necessarily an attested utterance. The current generic item-management interface should not be regarded as an implemented Malagasy curriculum.

The code identifiers `Faaloo` and `FaalooCore` are retained for compatibility with the existing package and application configuration.
