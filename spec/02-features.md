# 02 — Feature matrix

Priority: **P0** core parity, **P1** important, **P2** platform polish.
"Blood" is the package that owns the behaviour in `blood/packages/`.

## Drive and namespace

| Feature | Inputs and behaviour | Outputs | Errors | Pri | Blood |
| --- | --- | --- | --- | --- | --- |
| Personal drive | Select or create the private Telegram channel | Drive record, namespace root | Auth/Telegram errors | P0 | `auth`, `sync`, `projection` |
| Shared drives | Megagroup membership, create, join, leave | Drive list entries | Conflict/not found | P0 | `shared` |
| Folder create | Parent path, name | `TDX1 mkdir` op, dirent | Bad name, missing parent | P0 | `projection`, `sync` |
| Rename/move | Object id, target parent/name | `TDX1 rename/move` op | Name conflict, not found | P0 | `projection` |
| Delete / trash / restore | Object id, cascade flag | Tombstone ops | Not found, requires confirm | P0 | `projection`, `core` |
| Hard delete | Trash entry | Cleanup record, body cleanup | Needs `--yes`/confirm | P1 | `projection`, `mount_fs` |
| Search | Query string | Matching entries | None | P1 | `tdrive_ui` state |
| Sort and paginate | Folder listing, sort/cursor | Ordered page | Invalid cursor | P1 | `projection`, `gallery` |

## Transfers and imports

| Feature | Inputs and behaviour | Outputs | Errors | Pri | Blood |
| --- | --- | --- | --- | --- | --- |
| Single-file upload | Local path, destination path | Document message + `TDX1 f` op | Size/permission/network | P0 | `uploads`, `projection` |
| Multipart upload | Files > part limit (2 GB) split into immutable parts | Parts + manifest, one file | Uncertain publish, retry | P0 | `uploads`, `projection` |
| Resumable upload | Restart from confirmed parts after interruption | Continues without re-sending parts | Fingerprint mismatch | P1 | `uploads` |
| Folder upload/import | Local directory, collision policy | Multiple ops | Path safety, retries | P0 | `imports` |
| Archive import | `.zip`, `.tar`, `.tar.gz`, optional extract | Files/folders | Bad archive, traversal | P1 | `imports` |
| Folder download | Remote folder, local destination | Files staged then published | Partial failure, overwrite policy | P0 | `downloads` |
| File download / `get` | Remote path, local path | Bytes written atomically | No-clobber, not found | P0 | `downloads` |
| Transfers activity | Upload/download queue | Progress, speed, cancel, retry | Cancelled | P1 | `uploads`, `downloads`, `tdrive_ui` |
| Uncertain send recovery | Timeout after send | Check remote before retry | Duplicate risk | P1 | `uploads`, `sync` |

## Preview, streaming, media

| Feature | Inputs and behaviour | Outputs | Errors | Pri | Blood |
| --- | --- | --- | --- | --- | --- |
| Image/PDF/text/code preview | File entry | Rendered preview | Unsupported type | P1 | `media`, `tdrive_ui` |
| Photo/video gallery | Drive timeline | Keyset-paged grid | Empty timeline | P1 | `gallery` |
| Media streaming | File + byte range | Ranged bytes, leases | Range out of bounds, lease expiry | P0 | `media` |
| Encrypted streaming | Vault key + TDE1 object | Authenticated ranges | Wrong key, truncated | P0 | `crypto_stream`, `media` |
| Playback state | Player position | Persisted position | None | P2 | `media` |

## Backup

| Feature | Inputs and behaviour | Outputs | Errors | Pri | Blood |
| --- | --- | --- | --- | --- | --- |
| Photo/video backup | Selected folders, device id | Encrypted files under `Photo backup/<device>/<source>` | Size > 4 GiB, permission | P1 | `backup` |
| Backup queue | Pause/resume/retry, restart state | Progress, ledger | None | P1 | `backup` |

## Encryption

| Feature | Inputs and behaviour | Outputs | Errors | Pri | Blood |
| --- | --- | --- | --- | --- | --- |
| Vault setup/unlock | Password, optional hint | Wrapped master key, key-check marker | Wrong password | P0 | `vault` |
| Password change | Old + new password | Re-wrapped key (same master key) | Wrong password | P1 | `vault` |
| Encrypted upload | Vault key + plaintext | TDE1 ciphertext object | Unknown plaintext length | P0 | `crypto_stream`, `uploads` |
| Key lease/zeroing | Consumer ownership | Owned copies cleared on use | — | P0 | `vault` |
| Per-file key derivation | Master key + 16-byte salt | 32-byte file key | Invalid parameters | P0 | `vault`, `crypto_stream` |

## Sharing

| Feature | Inputs and behaviour | Outputs | Errors | Pri | Blood |
| --- | --- | --- | --- | --- | --- |
| Invite links | Create instant or approval-required | Invite record | Revoked/expired | P1 | `shared` |
| Join request review | Approve/deny | Membership | Already member | P1 | `shared` |
| Uploader attribution | Message sender | Uploader shown in listing | Unknown sender | P1 | `shared`, `projection` |
| Shared copy | Source entry → personal drive | New file/ops | Source missing | P1 | `shared` |

## Mounts and automation

| Feature | Inputs and behaviour | Outputs | Errors | Pri | Blood |
| --- | --- | --- | --- | --- | --- |
| WebDAV mount | Drive id, port, credentials | Local HTTP endpoint, OS mount | Locked vault, port in use | P1 | `mount_dav`, `daemon` |
| Mounted writes | PUT/MKCOL/MOVE/DELETE | Journaled ops, staged ciphertext | Locked, conflict | P1 | `mount_fs`, `mount_dav` |
| Write recovery | Journal + cleanup plans | Reconcile or clean up | Unreconciled | P1 | `mount_fs` |
| CLI | See [05-interfaces.md](05-interfaces.md) | Text or JSON | Exit codes 0–6 | P0 | `tdrive_cli` |
| Daemon | Local RPC, single owner | Session, engine host | Second owner refused | P1 | `daemon` |
| Sync | Scan, diff, live updates, backfill | Updated projection | Watermark gaps | P0 | `sync` |
| Rebuild | Replay Telegram history | Rebuilt projection | Tampered/malformed rows | P0 | `projection`, `store` |
| Login / session | API id/hash, phone, code, 2FA | Session state | Flood wait, bad code | P0 | `auth`, `tg_client`, `tg_protocol` |

## Repair and diagnostics

| Feature | Inputs and behaviour | Outputs | Errors | Pri | Blood |
| --- | --- | --- | --- | --- | --- |
| Reconnect / drive recovery | Health probe, re-open channel | Restored state | Auth lost | P1 | `sync`, `auth` |
| Update check | Release metadata | Version/manifest | Signature mismatch | P2 | `mount_fs` (updater) |

## Shells

| Shell | Status |
| --- | --- |
| Native desktop (`tdrive_ui`) | Blood `pkg/ui` window: auth, vault, browser, gallery, activity, settings, dialogs, mobile layout under 720 pt |
| Android (`tdrive_android`) | NativeActivity + `ui.android` C host, signed APK |
| CLI (`tdrive_cli`) | Blood binary |
| Web/Svelte frontend | Removed — not part of the port |
| macOS/iOS packaging | Out of scope for this repository's CI |
