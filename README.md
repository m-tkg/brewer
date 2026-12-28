# Brewer

A personal macOS menu bar app for checking, inspecting, installing, and upgrading Homebrew formulae and casks. Brewer also supports uninstalling and pinning formulae, search, cleanup, and an operation history.

## Install and update

Download [Brewer.zip](https://github.com/m-tkg/brewapp/releases/latest/download/Brewer.zip), extract it, and move Brewer.app to /Applications. Choose **More → Check for Brewer Updates…** or use Settings to check GitHub Releases. Confirm the update to install and restart. Finish queued Homebrew operations first.

## Release

Push a stable tag such as `v1.0.1`. The Release workflow uses the numeric tag as the app version, signs with Developer ID, notarizes and staples the app, and publishes Brewer.zip. To retry a failed build, rerun the workflow on the same tag. Keep MARKETING_VERSION in project.yml in sync for local builds.

## Build

Requires macOS 26+, Xcode 27+, and XcodeGen.

```sh
xcodegen generate
xcodebuild -scheme Brewer -destination 'platform=macOS' build
xcodebuild -scheme Brewer -destination 'platform=macOS' test
```

The app runs locally without App Sandbox. To install, run `scripts/install.sh`; it builds Release and copies Brewer.app to `/Applications`.

## Features

- Automatic and on-demand update checks, with configurable intervals from 30 minutes to 24 hours.
- Upgrade one or all outdated packages, with a serial operation queue, live output, cancellation, and failure details.
- Browse installed formulae and casks, inspect package details, search Homebrew, install and uninstall packages, and pin or unpin formulae.
- Cleanup preview and confirmed `brew cleanup`, with the estimated disk space and planned item count.
- Activity and persistent operation history, with configurable retention from 7 to 365 days.
- Optional launch at login, managed through macOS Login Items.

## Settings and data

The Settings page controls the update check interval, history retention, launch at login, and Homebrew cleanup. Brewer stores history as JSON files under `~/Library/Application Support/Brewer/history/`; preferences are stored in the `io.github.m-tkg.Brewer` UserDefaults domain. Cleanup preview runs `brew cleanup -n`; it does not modify packages or caches.

## License

[MIT](LICENSE)
