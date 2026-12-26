# 10 — Parity test plan

## How to run

```sh
cd blood
blood check --all-errors
blood test --all-reaching
bash android/build_apk.sh "" /tmp/tdrive-android-arm64.apk   # needs SDK + NDK
```

CI: `.github/workflows/release.yml` (Linux, Windows, Android). The Go reference
suite remains `go test ./cmd/... ./backend/...`.

## Acceptance criteria by package

| Package | Blood tests | Covers |
| --- | ---: | --- |
| `core` | 11 | domain types, limits, paths, ranges |
| `tg_protocol` | 43 | TL codec, framing, auth state, flood wait |
| `tg_client` | 47 | client retries, live updates, session |
| `tg_live` | 13 | live operation handlers |
| `store` | 17 | replay log, watermarks, snapshots, journal |
| `projection` | 25 | `ProjectFromOp`, validation, multipart, writable projection |
| `sync` | 14 | scan, diff, live updates, backfill |
| `uploads` | 14 | planning, multipart, resumable, retry |
| `downloads` | 20 | file/folder downloads, staging, publish |
| `imports` | 33 | folder and archive import, merge/skip/retry |
| `vault` | 25 | KDF bounds, wrap/unwrap, leases, key derivation |
| `crypto_stream` | 10 | TDE1 layout, ranges, truncation, empty file |
| `media` | 30 | ranges, leases, capabilities, player/preview state |
| `gallery` | 16 | timeline, keyset paging, cache bounds |
| `shared` | 22 | membership, invites, join review, copies |
| `backup` | 24 | ledger, queue, discovery, scope |
| `mount_dav` | 38 | WebDAV methods, XML, paths, locks, router |
| `mount_fs` | 11 | journal, recovery, lock, updater |
| `auth` | 35 | login/session/encryption policy, startup |
| `daemon` | 25 | protocol, single-owner host, engine, updater |
| `tdrive_cli` | 20 | parsing, JSON envelope, exit codes, manifest |
| `tdrive_ui` | 36 | reducer, navigation, keyboard, mobile layout, gallery |
| `tdrive_engine` | 4 | cross-package end-to-end workflows |
| `tdrive_android` | 1 | MediaStore scan parsing (needs NDK headers) |

Expected result: 533 passed, 0 failed, 1 refused on a host without the Android
NDK (`tdrive_android`), 0 on a host with the NDK.

## Fixture and screenshot checks

- Screenshots in [`assets/screenshots/`](assets/screenshots/): compare layout,
  spacing, typography, colour, icons and responsive behaviour against the
  reference (`00-original-ui-reference.png`).
- Desktop 1480×853; mobile 412×915 (matching the `tdrive_ui` mobile test).
- States to compare: empty drive, populated drive, locked file, gallery,
  activity/transfers, settings, dialogs, mobile shell.

## Behavioural checks

| Check | How to verify | Pass criteria |
| --- | --- | --- |
| `TDX1` wire round-trip | `blood test` projection/wire cases | exact op/type/name/path fields, malformed rejected |
| Rebuild from replay | projection/store tests | project before/after replay equals |
| Multipart visibility | projection/upload tests | one file entry, parts hidden |
| Uncertain send | uploads/sync tests | remote checked before retry |
| Vault wrong password | vault tests | generic auth failure, no key leak |
| TDE1 empty/64 KiB | crypto_stream tests | 66 / 65,618-byte sizes, empty final chunk |
| Range + truncation | crypto_stream/media tests | bad tail rejected before reader publish |
| Crystal-CLI JSON | `tdrive_cli` tests + `tdrive version --json` | one object, schema_version 1, exit codes |
| `--non-interactive` | cli tests | no prompts, `--password-stdin` required |
| Mount write journal | mount_fs tests | interrupted commit reconciled |
| Backup queue | backup tests | restart restores queue, originals untouched |
| Mobile layout | `tdrive_ui` 412×915 test | mobile shell renders without trapping |
| Android APK | release workflow | signed APK verifies with `apksigner` |
| Release artifacts | workflow run | Linux, Windows, Android artifacts uploaded |
