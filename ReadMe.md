<p align="center">
  <img src="docs/branding/simple-notch-icon.png" alt="Simple Notch icon" width="128">
</p>

<h1 align="center">Simple Notch</h1>

<p align="center">The MacBook notch, working like the Dynamic Island on iPhone.</p>

Simple Notch turns the notch into a small, quiet surface for what is happening on your Mac. It stays compact until something needs you: a new song starts, a Focus changes, a timer runs out. Then it expands, says what happened, and folds back.

> **Early stage.** It works, but it is still being slimmed down from [Atoll](https://github.com/Ebullioscopic/Atoll), which it forks. Some of Atoll's features are still here and will go. See [the plan](docs/FORK_PLAN.md) (in Ukrainian).

## What it does

- **Music.** Shows what is playing from Apple Music or any app that reports to macOS. Controls, a Favorite star for Apple Music, and a mini player: when the track changes, the notch expands around the artwork with the title and artist, then folds back. You choose how long it stays, from 1 to 4 seconds.
- **Today.** When nothing is playing, the open notch shows today's events and your reminders for today, which you can tick off.
- **Focus.** When a Focus changes, the notch shows its icon, name and On or Off, even over music. A small icon stays while nothing else is showing.
- **Live activities.** Timers, reminders, screen recording, charging and AirPods in the closed notch.
- **Privacy indicators.** An indicator whenever the camera or microphone is in use.
- **Volume and brightness** shown in the notch instead of the system overlay.
- **Lock screen** music, timer and reminder widgets, and a clipboard history.

## Install

**[Download SimpleNotch.dmg](https://github.com/oleg-morgalyuk/SimpleNotch/raw/dev/SimpleNotch.dmg)**, open it, and drag **Simple Notch** to **Applications**. This is the latest preview build; it is a plain file in this repository (about 21 MB), not a published release.

To build the installer yourself, which takes a few minutes and needs Xcode (see [Build from source](#build-from-source)):

```sh
git clone https://github.com/oleg-morgalyuk/SimpleNotch.git && cd SimpleNotch
./scripts/make-dmg.sh      # writes dist/SimpleNotch-<version>.dmg
```

**The app is not notarized**, because that needs a paid Apple developer account. macOS will not open a downloaded copy straight away. Try to open it once, then go to **System Settings → Privacy & Security** and click **Open Anyway**. A copy you build yourself opens normally.

On first launch Simple Notch asks for:

- **Accessibility**, to replace the system volume and brightness overlays. Add it in **System Settings → Privacy & Security → Accessibility**.
- **Calendar and Reminders**, for the Today view and reminder activities.

Both are optional.

## Requirements

macOS 26 or later. Designed for MacBooks with a notch. External displays get an island-shaped version.

## Build from source

You need a recent Xcode and its Metal Toolchain (`xcodebuild -downloadComponent MetalToolchain`). No Apple developer account is needed: the app is signed to run locally.

```sh
open DynamicIsland.xcodeproj   # select the DynamicIsland scheme and run
```

The project and scheme keep the name `DynamicIsland`. The app itself is `SimpleNotch`.

## Fork notice

Simple Notch is a modified version of [Atoll](https://github.com/Ebullioscopic/Atoll) 3.1.0, modified since December 2026. Atoll is built on [boring.notch](https://github.com/TheBoredTeam/boring.notch). Thank you to both projects and their contributors.

Atoll also credits [Stats](https://github.com/exelban/stats), [SkyLightWindow](https://github.com/Lakr233/SkyLightWindow), [rtaudio](https://github.com/ZephyrCodesStuff/rtaudio), [SwiftTerm](https://github.com/migueldeicaza/SwiftTerm), [DynamicNotch](https://github.com/jackson-storm/DynamicNotch), [OpenUsage](https://github.com/robinebers/openusage), [OpenRouter](https://openrouter.ai), [Open-Meteo](https://open-meteo.com), Wick, [Alcove](https://tryalcove.com), and the Fingerprint Scan animation by Eddy Gann via LottieFiles.

Simple Notch is not affiliated with Atoll or Apple. "Dynamic Island" is Apple's name for its iPhone feature.

## License

GPL-3.0. See [LICENSE](LICENSE), [NOTICE](NOTICE), [TRADEMARKS](TRADEMARKS) and [COPYRIGHT_ASSETS](COPYRIGHT_ASSETS).
