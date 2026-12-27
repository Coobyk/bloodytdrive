# TDrive Blood port — parity report

Reference: Go backend at the repository root (`cmd/`, `backend/`) and the
upstream Wails app. Port: `blood/` workspace (23 packages). Spec:
[`spec/`](spec/README.md).

## Verification

| Command | Result | Evidence |
| --- | --- | --- |
| `blood check --all-errors` | ok | CI run [52004865114](https://github.com/Coobyk/bloodytdrive/actions/runs/52004865114) |
| `blood test --all-reaching` | 533 passed, 0 failed, 1 refused (`tdrive_android`, no NDK on host) | same run |
| `blood build tdrive_cli.main` | ok (Linux, Windows) | same run |
| `blood build tdrive_ui.main` | ok (Linux, Windows) | same run |
| `bash android/build_apk.sh` | ok, signed arm64 APK | same run |
| Go reference `go test ./cmd/... ./backend/...` | CI `ci.yml` | `.github/workflows/ci.yml` |

Counts per package are listed in [spec/10-parity-test-plan.md](spec/10-parity-test-plan.md).

## Feature checklist

| Area | Feature | Blood package | Status |
| --- | --- | --- | --- |
| Storage | Telegram MTProto codec/session/flood wait | `tg_protocol` | ported |
| Storage | Client retries and live updates | `tg_client`, `tg_live` | ported |
| Storage | Replay log, watermarks, snapshots, journal | `store` | ported |
| Storage | Projection of `TDX1` ops, validation, multipart | `projection` | ported |
| Storage | Scan, diff sync, backfill, live signals | `sync` | ported |
| Files | Folder create/rename/move/delete/trash/restore | `projection`, `core` | ported |
| Files | Single and multipart upload, resume, retry | `uploads` | ported |
| Files | File/folder download, staging, publish | `downloads` | ported |
| Files | Folder and zip/tar import, merge policy | `imports` | ported |
| Crypto | Vault (Argon2id wrap, key check, leases) | `vault` | ported |
| Crypto | TDE1 chunked stream + authenticated ranges | `crypto_stream` | ported |
| Media | Byte ranges, leases, sessions, preview/player state | `media` | ported |
| Media | Gallery timeline, keyset paging, cache | `gallery` | ported |
| Sharing | Membership, invites, join review, copies | `shared` | ported |
| Backup | Encrypted photo/video backup ledger and queue | `backup` | ported |
| Mount | WebDAV router/methods/XML/locks | `mount_dav` | ported |
| Mount | Write journal, recovery, lock, updater | `mount_fs` | ported |
| CLI | Parser, JSON contract, exit codes, manifest, help | `tdrive_cli` | ported |
| Daemon | Protocol, single-owner engine host | `daemon` | ported |
| Auth | Onboarding, session restore, encryption policy | `auth` | ported |
| UI | Native desktop shell, browser, gallery, activity, settings | `tdrive_ui` | ported |
| UI | Mobile responsive shell (< 720 pt) | `tdrive_ui` | ported |
| Android | NativeActivity host + signed APK | `tdrive_android` | ported |
| Integration | Cross-package workflows | `tdrive_engine` | ported |

## Known differences

- Blood is pre-alpha; live MTProto authentication and a real socket transport
  are represented by protocol state machines and test doubles in this rewrite.
- The desktop shell runs on the Blood state reducer with in-memory sample data
  in tests; the live worker is wired separately.
- The Svelte/web frontend, browser contract suite, macOS packaging and iOS
  builds are out of scope.
- `tdrive_android`'s host C test needs the Android NDK; CI treats that single
  refusal as expected on hosts without it.
- Windows uses Blood 0.0.21 (first release with a Windows binary); Linux and
  Android use 0.0.20.

## Legacy source scan

`scripts/scan_legacy_sources.py` from the port-project skill reports:

- **Go**: 672 `.go` files plus `go.mod`/`go.sum` — intentionally retained as the
  behavioural reference until the port is accepted. Not part of the Blood build
  or release artifacts.
- **JavaScript**: `launch-video/package.json` — separate marketing project,
  not part of the app.
- **Svelte**: none (frontend removed in `467471d2`).

Exclude those paths when running the scan for a clean result:

```sh
python3 <skill>/scripts/scan_legacy_sources.py . --language go \
  --exclude backend cmd go.mod go.sum
```

## Clean-install check

Downloaded the Linux artifacts from CI run
[52004865114](https://github.com/Coobyk/bloodytdrive/actions/runs/52004865114)
into a fresh Heaven sandbox (no toolchain installed):

- `sha256sum -c checksums.txt` → both binaries `OK`.
- `./tdrive version --json` → `{"schema_version":1,"ok":true,"command":"version","data":{"version":"0.1.0","commit":"blood","protocol":1}}`.
- `./tdrive commands --json` and `./tdrive --help` render the manifest and command list.
- `ldd tdrive-ui` reports only documented runtime libraries (wayland,
  xkbcommon, xcb, wgpu-native, harfbuzz, fontconfig, freetype), which the
  README lists as prerequisites.

## Release

Published [v3.1.0](https://github.com/Coobyk/bloodytdrive/releases/tag/v3.1.0)
with Linux CLI/UI, Windows CLI/UI, the signed Android APK and `checksums.txt`.

Verified in a fresh Heaven sandbox from the published release asset: the
downloaded `tdrive-v3.1.0-linux-amd64` matches `checksums.txt`, and
`./tdrive version --json` returns `{"version":"0.1.0","commit":"blood","protocol":1}`.
