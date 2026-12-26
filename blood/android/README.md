# TDrive Blood on Android

The Blood desktop shell in `packages/tdrive_ui` is responsive. Windows narrower
than 720 logical points automatically use the mobile layout: a compact top bar,
a full-width search field, touch-sized 62-point rows, a two-column photo grid,
an Activity tab, Settings, and a bottom tab bar.

## Host

Android uses `ui.android.Surface` from Blood's `ui.android` package, which
expects a `libtdrive.so` Blood `cdylib` implementing the `AndroidApp.h` ABI:

- `blood_android_open`
- `blood_android_close`
- `blood_android_event`
- `blood_android_snapshot`

The C23 `ANativeActivity` host lives beside the package at
`.blood/pkgs/<ui.android>/host/`. It handles the Vulkan surface, Choreographer,
input queue, soft keyboard, and accessibility bridge. `AndroidManifest.xml` in
this directory launches `android.app.NativeActivity` with
`android:hasCode="false"`.

## Build

Set up the Android SDK (platform 34, build-tools 34), a JDK and the NDK, then:

```sh
blood pkg fetch
bash blood/android/build_apk.sh
```

This follows the same `ui.android` NativeActivity path as Bastion:

- `blood build tdrive_android.android_main --emit cdylib --target android-arm64`
  builds `libtdrive.so`. The `ui.android` C23 host sources are compiled into the
  cdylib through the `ffi` link block in `packages/tdrive_android/package.blood`.
- `build_apk.sh` links `AndroidManifest.xml` with `aapt2`, adds the native
  library, aligns with `zipalign`, and signs the APK with `apksigner` (a debug
  keystore by default; `ANDROID_KEYSTORE_FILE`, `ANDROID_KEY_ALIAS`,
  `ANDROID_KEYSTORE_PASSWORD` and `ANDROID_KEY_PASSWORD` override it).

The `@android:style/Theme.DeviceDefault.NoActionBar` theme keeps the app
edge-to-edge with the mobile shell's own safe-area padding.

The older `build-host.sh` script still compiles the host objects separately and
prints a manual link command.

## Verification

The mobile UI is covered by `blood test`:

- `draws the mobile shell and gallery without trapping` renders the 412×915
  phone viewport in the explorer, Gallery, and Settings states.

Cross-compiling the full APK requires the Android SDK and NDK, which are not
installed in this build container. The Blood code, host script, manifest, and
mobile tests are in place for a host with the NDK.
