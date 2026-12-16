# Potatosama AniDash v4.2.0

This release integrates upstream AniDash v4.2.0 into the independently maintained Potatosama edition.

## Upstream improvements

- Improved Hindi source discovery, extension support, and source routing.
- Added audio-aware HLS downloads and Android audio/video muxing.
- Improved extension repository handling, including protobuf extension metadata.
- Improved MyAnimeList OAuth configuration and login reliability.
- Added regression coverage for extension routing, HLS audio downloads, and OAuth configuration.

## Potatosama edition

- Preserves the existing Android application ID, release signing setup, custom interface, and Kou Mabuchi launcher artwork.
- Checks for releases from `pagecraft-max/Potatosama` and downloads APKs published by this repository.
- Includes universal, arm64-v8a, armeabi-v7a, and x86_64 Android APK variants.

All downloadable builds for this edition are published separately in the [Potatosama releases](https://github.com/pagecraft-max/Potatosama/releases).
