# Faʿloo Malagasy

Faʿloo Malagasy is a language-learning application for iOS and Android, currently in development. Its intended scope includes Malagasy vocabulary, grammar and the use of the language in context.

The present implementation provides the application structure, navigation and local storage. The Malagasy curriculum and its associated learning interfaces are yet to be implemented.

## Project structure

| Path | Purpose |
| --- | --- |
| [Sources/Faaloo](Sources/Faaloo/) | Application and user interface |
| [Sources/FaalooCore](Sources/FaalooCore/) | Shared data model and persistence |
| [Darwin](Darwin/) | Apple platform project |
| [Android](Android/) | Android platform project |
| [Tests](Tests/) | Package tests |

## Development

The application uses Swift 6.4 and [Skip](https://skip.dev/). The package declares iOS 27 and macOS 27 as its Apple deployment targets.

The [build workflow](.github/workflows/build.yml) exports an unsigned iOS IPA and an Android APK. Android release signing depends on the repository's signing configuration.

## Linguistic material

Learning materials are to distinguish attested Malagasy usage from pedagogical examples and identify regional varieties where the evidence permits. Source attribution and editorial status should accompany lexical, grammatical and textual material.

