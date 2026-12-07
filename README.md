# PaceLaps SimHub plugin

A SimHub plugin that brings PaceLaps race control calls into SimHub: on your overlay and dashboards, on your wheel's
and button box's LEDs, and as sounds. It only shows what race control sends to your car and holds no race logic.

Download it and read how to set it up on pacelaps.com: [the SimHub plugin guide](https://pacelaps.com/docs/race-control/simhub)
and [Downloads](https://pacelaps.com/download). It works with [PaceLaps Race Control](https://pacelaps.com/race-control),
race control for iRacing leagues.

## Status

Released (see `CHANGELOG.md`): the plugin with its properties, events, tones and settings page, and three Dash Studio
overlays (Card, Solid, Strip). An LED profile and a layer for existing dashboards come next.
What the plugin offers in SimHub: `docs/properties.md`.
Installing it as a driver: `docs/install.md`.

## How it connects

1. Join your league on the driver page as usual.
2. Copy one of your **overlay URLs** from the driver page and paste it into the plugin's settings.

The plugin then gets exactly what that overlay gets: the calls for your car, your class and everyone, at the same
moment as every other driver's screen. **New overlay URLs** or **Turn off** on the driver page disconnect it.

## Build and test

Needs the .NET SDK 10 (`global.json`).

```
dotnet test tests/PaceLaps.SimHub.Core.Tests
```

builds the core library (`src/PaceLaps.SimHub.Core`, netstandard2.0 so SimHub's .NET Framework 4.8 loads it) and runs
its tests (`tests/PaceLaps.SimHub.Core.Tests`). CI (`.github/workflows/ci.yml`) runs them and builds the overlays on
every push; it can't build the plugin itself (below).

The plugin itself (`src/PaceLaps.SimHub`, .NET Framework 4.8) needs SimHub installed: it compiles against SimHub's
DLLs (`SIMHUB_INSTALL_PATH`, else `C:\Program Files (x86)\SimHub\`). To build it and copy it into SimHub (close
SimHub first, it locks the DLLs):

```
dotnet build src/PaceLaps.SimHub -p:DeployToSimHub=true
```

Then start SimHub, enable the PaceLaps plugin when SimHub asks, and open **PaceLaps** in the left menu. The plugin is
two files: `PaceLaps.SimHub.dll` and `PaceLaps.SimHub.Core.dll` (SimHub already has Newtonsoft.Json and NAudio).

### Overlays

Three Dash Studio overlays in PaceLaps' look, all reading the same properties; drivers pick one:

- **PaceLaps Card** (the default): the call on dark glass with a colour bar and a small race control header.
- **PaceLaps Solid**: the call as a banner filled in its colour, like the driver page.
- **PaceLaps Strip**: one slim line for the top of the screen.

They are built from `tools/PaceLaps.Overlays` (the designs in `Designs.cs`) into `overlay/dist/*.simhubdash`:

```
dotnet run --project tools/PaceLaps.Overlays
```

Import a `.simhubdash` in SimHub's Dash Studio. They bundle Inter (`overlay/fonts`, SIL Open Font License). The
build refuses a formula that reads a property the plugin doesn't have.

### Release ZIP

```
powershell -File scripts/package.ps1
```

runs the tests, builds the plugin and the overlays, and writes `artifacts/PaceLaps-SimHub-<version>.zip` (the two DLLs,
`Overlays/`, `INSTALL.md` from `docs/install.md`, `properties.md`, the licence) and its `.sha256` file. The version is
in `Directory.Build.props`.

### Release

1. Give `## Unreleased` in `CHANGELOG.md` the version from `Directory.Build.props` and the date
   (`## 0.1.0 – 2026-12-04`), commit and push `main`.
2. `powershell -File scripts/release.ps1` (on a PC with SimHub and the GitHub CLI) checks `main` and the changelog,
   builds the ZIP, tags `v<version>` and creates the GitHub release with the ZIP and its checksum (a prerelease below
   1.0).
3. The release starts `.github/workflows/downloads.yml`, which signs the ZIP with minisign (the environment
   `release` holds the key, `MINISIGN_KEY`; `minisign.pub` is in this repository and on pacelaps.com/download),
   attaches `zip.minisig` to the release and publishes it on downloads.pacelaps.com (an unsigned release is refused):
   `simhub/<version>/`, `simhub/latest.zip`, `simhub/latest.json` and `simhub/changelog.json` for the website's
   download page (`scripts/upload-downloads.ps1`; `-DryRun` to try it locally). It needs the repository secrets
   `R2_ACCESS_KEY_ID`, `R2_SECRET_ACCESS_KEY`, `R2_ENDPOINT` and `R2_BUCKET`. Run it by hand with a tag to repeat a
   failed upload.

Then raise the version in `Directory.Build.props` for the next release.

The message formats are in `contracts/`, a copy of the web service's. `scripts/sync-contracts.ps1` refreshes it from a
web service checkout next to this one; a test fails while the copy is out of date.

## Tested with

SimHub 9.13.3 (2026-11-12).

## Layout

```
src/PaceLaps.SimHub.Core/          connection, clock offset, show-at timing, state (no SimHub reference)
src/PaceLaps.SimHub/               the SimHub plugin: properties, events, tones, settings page
tests/PaceLaps.SimHub.Core.Tests/  unit tests with a fake clock, server and socket, and the overlays' checks
tools/PaceLaps.Overlays/           builds the three Dash Studio overlays
overlay/fonts/                     Inter, bundled with the overlays
contracts/                         the shared message schemas and examples (copied)
docs/simhub-notes.md               what we found out about SimHub
```

## Licence

GPL-3.0 (`LICENSE`).
