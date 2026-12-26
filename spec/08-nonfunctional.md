# 08 — Non-functional requirements

## Security and privacy

- Never log credentials, API hashes, session material, vault passwords, keys or
  decrypted user content.
- Preserve encryption formats (TDE1, vault envelope), key ownership, leases and
  zeroing behaviour; never weaken them for convenience.
- Validate paths, identifiers and permissions at service boundaries.
- Scope every async operation, cache and persisted record by account and
  channel; a drive switch must not redirect in-flight work.
- Telegram, caches and the local SQLite database are treated as untrusted
  storage for confidentiality.
- Vault key lives in memory only while unlocked; copies cleared best-effort.
- Backup is encrypted and personal-drive-only.
- Secrets stay in the OS user config directory with normal file permissions;
  daemon sockets and Windows pipes are per-user restricted.
- Blood's cryptography and TLS are unaudited; live MTProto auth/transport is
  represented by state machines and test doubles in this rewrite.

## Compatibility and format stability

- Existing drives written by the Go client must open unchanged: `TDX1` wire
  format, TDE1 layout, vault parameters.
- JSON schema is versioned (`schema_version: 1`); error codes are stable
  identifiers.
- CLI exit codes 0–6 and flag semantics are part of the contract.

## Performance

- Gallery uses keyset pagination, anchors and a bounded cache; large libraries
  must not load whole timelines.
- Renditions are cached per file; streaming supports ranged reads and shared
  leases so previews do not re-download whole files.
- Multipart uploads resume rather than restart; transfers are concurrent with
  backoff and cancellation.
- UI interactions avoid rebuilding the entire state unnecessarily; the shell
  runs without a browser engine.

## Platform support

| Platform | Desktop app | CLI | Android |
| --- | --- | --- | --- |
| Linux amd64 | Blood `tdrive_ui` | Blood `tdrive_cli` | n/a |
| Windows amd64 | Blood `tdrive_ui` | Blood `tdrive_cli` | n/a |
| Android arm64 | n/a | n/a | NativeActivity APK |
| macOS/iOS | Out of scope for this repository's CI | out of scope | n/a |

- Linux mounts depend on GIO/GVfs and the WebDAV backend.
- Windows mounts default to `T:` with a 50 MB default WebDAV limit in the OS.
- Mobile layouts switch at 720 logical points.

## Accessibility and UI

- Keyboard-only navigation of the file grid, dialogs and actions; focus trap
  and restore.
- Touch-sized rows (62 points) on mobile.
- Light and dark themes persisted locally.
- Empty, loading, error and locked states render explicit text.

## Offline and reliability

- Offline commands (`version`, `commands`, `help`) need no daemon or network.
- Failures are retryable where marked; uncertain sends are reconciled instead
  of duplicated.
- SQLite projection is rebuildable; replay log and mount journal survive
  crashes; interrupted writes recover safely.
- Local daemon gives one owner at a time to avoid concurrent state mutation.
