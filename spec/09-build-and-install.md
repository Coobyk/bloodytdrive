# 09 — Build and install

## Original (Go reference)

Built with Go modules (`go.mod`, `go.sum`) and the Wails desktop packaging.

```sh
go test ./cmd/... ./backend/...
go vet ./cmd/... ./backend/...
```

Historical releases shipped macOS zips, Windows setup/MSI/portable, Linux
AppImage and CLI archives (see the `v3.0.0` release).

## Blood workspace

Toolchain: Blood `0.0.20` (`blood toolchain install 0.0.20`), `BLOOD_CC` wrapper
for Linux UI builds (drops `-fno-gnu-inline-asm`), `XDG_CACHE_HOME` cache.

```sh
cd blood
blood pkg fetch
blood check --all-errors
blood test --all-reaching
blood build tdrive_cli.main -o /tmp/tdrive
blood build tdrive_ui.main -o /tmp/tdrive-ui
```

Local dependencies: `clang` 19, wgpu-native v29.0.1.1, X11/Wayland, Vulkan,
fontconfig/freetype/harfbuzz.

Android:

```sh
bash blood/android/build_apk.sh "" out/tdrive-android-arm64.apk
```

Requires the Android SDK (platform 34, build-tools 34), JDK 17 and NDK
27.0.12077973; `blood build tdrive_android.android_main --emit cdylib --target
android-arm64` links the `ui.android` C23 host.

## CI and release workflow

`.github/workflows/release.yml` runs on `v*` tags and `workflow_dispatch`:

| Job | Runner | Outputs | Artifact |
| --- | --- | --- | --- |
| Build (linux/amd64) | ubuntu-24.04 | `tdrive-<version>-linux-amd64`, `tdrive-ui-<version>-linux-amd64`, `checksums.txt` | `blood-linux-amd64` |
| Build (windows/amd64) | windows-latest | `tdrive-windows-amd64.exe`, `tdrive-ui-windows-amd64.exe` | `blood-windows-amd64` |
| Build (android/arm64) | ubuntu-24.04 | signed `tdrive-<version>-android-arm64.apk` | `blood-android-arm64` |
| Release | ubuntu-22.04 (tags only) | draft GitHub Release with all artifacts and release notes | — |

Toolchain pins: Linux and Android use Blood `0.0.20`; Windows uses `0.0.21`
(the first release with a Windows zip) and refreshes the lockfile for that
toolchain before fetching. The Linux/Android test step tolerates the single
`tdrive_android` host refusal when the NDK is not on the host; everything else
must pass.

## Install expectations

- Users install prebuilt artifacts from Releases without a local toolchain.
- Android: download the signed arm64 APK, allow install, open; updates install
  over the existing certificate.
- Desktop/CLI: downloadable executables; `tdrive` CLI can be placed on `PATH`.
- Config and session files live in the OS user config directory; no installer
  or admin rights required.
- Release notes are selected from `.github/release-notes/<tag>.md` when
  present.
