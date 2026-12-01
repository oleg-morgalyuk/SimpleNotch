# Simple Notch

A small macOS app that makes the MacBook notch behave like the Dynamic Island on iPhone.

> **Work in progress.** No builds are published yet, and most of the planned simplification is still ahead. See [the plan](docs/FORK_PLAN.md) (in Ukrainian).

## Fork notice

Simple Notch is a modified version of [Atoll](https://github.com/Ebullioscopic/Atoll) 3.1.0, modified since December 2026. Atoll is built on [boring.notch](https://github.com/TheBoredTeam/boring.notch). Thank you to both projects and their contributors.

Atoll also credits [Stats](https://github.com/exelban/stats), [SkyLightWindow](https://github.com/Lakr233/SkyLightWindow), [rtaudio](https://github.com/ZephyrCodesStuff/rtaudio), [SwiftTerm](https://github.com/migueldeicaza/SwiftTerm), [DynamicNotch](https://github.com/jackson-storm/DynamicNotch), [OpenUsage](https://github.com/robinebers/openusage), [OpenRouter](https://openrouter.ai), [Open-Meteo](https://open-meteo.com), Wick, [Alcove](https://tryalcove.com), and the Fingerprint Scan animation by Eddy Gann via LottieFiles.

Simple Notch is not affiliated with Atoll or Apple.

## Requirements

macOS 26 or later.

## Build from source

You need a recent Xcode and its Metal Toolchain (`xcodebuild -downloadComponent MetalToolchain`). No Apple developer account is needed: the app is signed to run locally.

```sh
open DynamicIsland.xcodeproj   # select the DynamicIsland scheme and run
```

## License

GPL-3.0. See [LICENSE](LICENSE), [NOTICE](NOTICE), [TRADEMARKS](TRADEMARKS) and [COPYRIGHT_ASSETS](COPYRIGHT_ASSETS).
