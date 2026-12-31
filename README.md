<div align="center">

<a href="https://github.com/oviron/NagramXF-personal"><img src="https://raw.githubusercontent.com/oviron/oviron/main/brand/banner-NagramXF-personal.jpg" alt="Nagram XF, personal build: Nagram XF plus fixes still waiting upstream" width="100%"></a>

**English** · [Русский](README.ru.md)

<p>
  <a href="https://github.com/oviron/NagramXF-personal/releases/latest"><img src="https://img.shields.io/github/v/release/oviron/NagramXF-personal?style=flat-square&color=5CB3FF" alt="Release"></a>
  <a href="https://github.com/oviron/NagramXF-personal/actions/workflows/build.yml"><img src="https://img.shields.io/github/actions/workflow/status/oviron/NagramXF-personal/build.yml?branch=main&style=flat-square&label=build" alt="Build"></a>
  <img src="https://img.shields.io/badge/Android_8.1%2B-arm64-162B3D?style=flat-square" alt="Android 8.1 or newer, arm64">
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-GPL--3.0-2B6CB0?style=flat-square" alt="License: GPL-3.0"></a>
</p>

</div>

# Nagram XF, personal build

A build of [Nagram XF](https://github.com/Keeperorowner/NagramXF), an unofficial Telegram client for Android with most features of AyuGram and exteraGram. It takes the current `canary` branch of Nagram XF and adds fixes that are not merged there yet. This repository holds the build scripts and the releases; the code of the fixes is in [oviron/NagramXF](https://github.com/oviron/NagramXF).

**Status:** maintained build, released as needed. One APK for arm64 phones with Android 8.1 or newer. It is not an official Nagram XF or Telegram release.

What it adds to Nagram XF:

- the branches listed in [`branches`](branches), mostly fixes for notifications, forums and Ghost Mode, almost all of them open pull requests to Nagram XF;
- an updater that installs new versions from this repository's releases.

The notes of each [release](https://github.com/oviron/NagramXF-personal/releases) list the exact commits it was built from.

## Install

1. Download `NagramXF-<tag>-<versionCode>-arm64-v8a.apk` from the [latest release](https://github.com/oviron/NagramXF-personal/releases/latest). Its SHA-256 is in `SHA256SUMS`.
2. Open the file on the phone and allow installing from this source.

The package is `fork.risin42.nagramx.dev`, so the app installs next to official Telegram and does not share data with it. All builds are signed with the same key; the SHA-256 of the certificate is

```
f1bb85cb5122a47b1a6cb2a474de32d0878dad004bf3b63cc94a67b83f37a516
```

### Obtainium

Add `https://github.com/oviron/NagramXF-personal` as an app. Every release has a single APK, so no filter is needed. The release tag matches the `versionName` of the app.

## Update and uninstall

The first row of **N-Settings** shows the installed version and the state of the update. Tap it to check, or to download and install a known update. Long press turns the daily check on or off. The updater compares `versionCode`, and before installing it verifies the size, the SHA-256, the package name and the signature.

Android does not install an older build over a newer one. To go back, uninstall the app first; this deletes its local data, including saved deleted messages, and you will have to log in again. After uninstalling, end the session in **Settings > Devices** of another Telegram client.

## Limits and risks

- Ghost Mode, saved deleted messages and similar features of Nagram XF may break the [Telegram API Terms of Service](https://core.telegram.org/api/terms). Telegram can restrict accounts that use them.
- Only arm64 is built. For other architectures use the [Nagram XF releases](https://github.com/Keeperorowner/NagramXF/releases).
- Push notifications go through the Firebase project of Nagram XF, which is tied to its `api_id`. The build therefore uses that `api_id`. With another one, notifications arrive only while the app is running.

## How it works

This is not a separate fork. Most changes go to Keeperorowner/NagramXF as a pull request first; `personal/about`, the About screen, is only for this build. While the pull request is open, its branch from `oviron/NagramXF` is listed in `branches` and gets into this build. Once it is merged into `canary`, the line is removed. A few branches stay after their pull request was closed.

GitHub Actions builds it with [`build.yml`](.github/workflows/build.yml), started by hand:

1. Takes the current `canary` of Keeperorowner/NagramXF.
2. Merges the branches from `branches` in order. A branch that is already in `canary` is skipped with a warning. A conflict stops the build.
3. Stops if the last release was built from the same sources (the `source <hash>` line in its notes).
4. Builds `normalRelease` for arm64 and signs it with the key from the repository secrets.
5. Publishes a release with the APK, `update.json` for the updater and `SHA256SUMS`.

Tags look like `<Telegram version>-r<N>`, for example `13.5.0-r6`. `N` starts again at 1 with each Telegram version. `versionCode` is 100000 plus the number of the workflow run, so it only grows and every build installs over the previous one.

The updater reads `releases/latest/download/update.json` and does not use `api.github.com`, because the anonymous API limit of 60 requests an hour per IP address runs out quickly on a shared VPN.

## Test build

A run with the `test` field merges only the named branches of `oviron/NagramXF` into `canary` and builds a debug APK with the package `fork.risin42.nagramx.test` and the overlay from `test/`. The APK is kept as the `test-apk` artifact for 7 days, without a release:

```bash
gh workflow run build.yml -R oviron/NagramXF-personal -f test="fix/a fix/b"
gh run download <run id> -R oviron/NagramXF-personal -n test-apk -D <folder>
```

## Files

- `branches`: branches that are merged on top of `canary`.
- `personal.sh`: starts the build in GitHub Actions and waits for the result.
- `test/`: overlay for the test package: another name and icon, no notifications, pushes or autostart.
- `test-quiet.sh`: puts the test package to sleep on a phone connected over adb. The phone model is set in the script.

## Contributing

Report bugs of Nagram XF itself in [its issues](https://github.com/Keeperorowner/NagramXF/issues), and problems with this build [here](https://github.com/oviron/NagramXF-personal/issues). See also the common [contributing](https://github.com/oviron/.github/blob/main/CONTRIBUTING.md) and [security](https://github.com/oviron/.github/blob/main/SECURITY.md) notes.

## Related projects

- [taugram](https://github.com/oviron/taugram): Telegram for macOS with ghost mode, a fork of kidzyaka/taugram
- [regram](https://github.com/oviron/regram): Telegram for Windows 11 with ghost mode, a fork of Unigram
- [AyuGramDesktop](https://github.com/oviron/AyuGramDesktop): AyuGram builds on current Telegram Desktop, for Windows and macOS

## License and credits

[GPL-3.0](LICENSE), like Nagram XF. The app is the work of [Nagram XF](https://github.com/Keeperorowner/NagramXF), [Nagram X](https://github.com/risin42/NagramX) and the projects they build on.
