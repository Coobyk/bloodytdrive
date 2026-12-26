# 03 — Architecture

The Blood workspace in `blood/` mirrors the Go reference in `backend/`, `cmd/`
and the old Wails frontend. Every package depends on `core`
(`tdrive.core`) for domain types, limits and errors.

## Modules

| Blood package | Responsibility | Go reference |
| --- | --- | --- |
| `core` | Domain model, errors, limits, paths, ranges, view models | `backend/core`, `backend/projection` types |
| `tg_protocol` | MTProto TL codec, framing, auth/session state, flood wait | `backend/tgclient` protocol layer |
| `tg_client` | High-level Telegram client, retries, live updates | `backend/tgclient` |
| `tg_live` | Live operation handlers (`whoami`, etc.) | `backend/auth`, `backend/services` |
| `store` | Durable local state, replay log, watermarks, snapshots, journal | SQLite layers |
| `projection` | `ProjectFromOp`, validation, multipart and writable projection | `backend/projection` |
| `sync` | Initial scan, difference sync, live updates, backfill | `backend/sync`, `backend/backfill` |
| `uploads` | Upload planning, multipart, resumable jobs, retry rules | `backend/services/uploads` |
| `downloads` | File/folder downloads, staging, transactional publish | `backend/services/downloads` |
| `imports` | Folder and zip/tar imports, merge/skip/retry policy | `backend/services/imports` |
| `vault` | Argon2id + AEAD master key, leases, per-file key derivation | `backend/crypto/vault.go` |
| `crypto_stream` | TDE1 v1 chunked stream and authenticated random access | `backend/crypto/stream.go`, `random_access.go` |
| `media` | Byte ranges, capability sessions, leases, player/preview state | `backend/media` |
| `gallery` | Timeline indexing, keyset paging, anchors, bounded cache | `backend/services/gallery` |
| `shared` | Membership, invites, join review, shared copies | `backend/services/shared` |
| `backup` | Encrypted photo/video backup ledger and queue | `backend/photobackup` |
| `mount_dav` | WebDAV methods, XML, path safety, locks | `backend/mountdav` |
| `mount_fs` | Write journal/recovery, process lock, updater | `backend/mountfs`, `backend/mountadapter` |
| `tdrive_cli` | CLI parser, JSON contract, exit codes, help, manifest | `cmd/tdrive` |
| `daemon` | Local daemon framing and single-owner engine host | `backend/daemon` |
| `auth` | Login/onboarding, session restore, encryption policy | `backend/auth` |
| `tdrive_engine` | Cross-package integration facade and end-to-end tests | `backend/services` assembly |
| `tdrive_ui` | Native Blood desktop shell and state reducer | Wails frontend + `backend/ui` |
| `tdrive_android` | NativeActivity host and APK entry | mobile Wails host |

## Data flow

1. **Local mutation** → validated op → send to Telegram → `TDX1` message →
   receipt/answer.
2. **Telegram history or live update** → raw message → `Parse` → `ProjectFromOp`
   inside one SQLite transaction: append replay log, apply/record rejection,
   update derived namespace.
3. **Rebuild** replays `replay_log` in order through the same projector.
4. **Reads** (listing, preview, streaming, download) go through the projection
   and the media lease pool; encrypted reads require an unlocked vault key
   scoped to the personal drive.
5. **Mounts** translate OS WebDAV requests into the same operations and journal
   uncertain commits for recovery.

## State ownership

- Telegram is authoritative; SQLite is a rebuildable projection plus first-seen
  evidence, watermarks and local recovery records.
- The vault master key lives only in memory while unlocked; consumers hold
  owned copies via leases.
- One backend owner at a time: the GUI and the CLI daemon cannot both own state.
- Drive/account scope travels with async operations and caches; a drive switch
  must not redirect an in-flight operation.

## Shells

- **Desktop**: `tdrive_ui` is a pure reducer (`State`, `Msg`, `Effects`) plus
  `draw`; the integration layer (`tdrive_ui.live`) owns the MTProto connection
  and publishes events. Under 720 logical points it switches to the mobile
  shell.
- **Android**: `tdrive_android` exports the `AndroidApp.h` ABI as a cdylib and
  links the `ui.android` C23 NativeActivity host; `build_apk.sh` packages a
  signed APK.
- **CLI**: `tdrive_cli` routes argv locally or into one daemon RPC.

## External dependencies

- Telegram MTProto (parametrized by user-provided API id/hash).
- SQLite for the local projection.
- System WebDAV/GIO/GVfs for Linux mounts; `aapt2`, `zipalign`, `apksigner`,
  JDK and the Android NDK for the APK.
