# 07 — Behaviour and edge cases

## Remote operations and sync

- **Send first, project second**: a local mutation is sent to Telegram, then
  projected from the accepted message. A failed send may still exist remotely;
  the next sync reconciles it.
- **First-seen evidence**: `replay_log` stores the first observed raw header,
  hash, actor and operation. Editing a `TDX1` message afterwards does not
  rewrite historical evidence; malformed or unknown rows are recorded as
  rejected instead of applied.
- **Ordering**: projection applies in message order per channel; watermarks
  describe coverage, and a high message id alone does not prove complete
  history.
- **Rebuild**: ordered replay through the projector; stale scan rows are
  discarded and re-read on a new full scan.
- **Raw attachments**: ordinary chat attachments are not namespace entries.
  Indexed ownership checks exclude projected files, tombstones, retained
  content, multipart parts, renditions and cleanup records. Adoption for
  mutation requires the sender to be the current account.
- **Uncertain outcomes**: an uncertain final publish is checked remotely before
  retry so it is not duplicated.
- **Shared drives**: shared folders delete their contents after confirmation;
  shared mounts are read-only even when the API allows writes.

## Names and paths

- Names are URL-encoded in `TDX1`; paths are normalized before comparison;
  empty or malformed parent ids and object ids are rejected.
- Remote paths for drive-scoped JSON commands must be canonical absolute paths.
- Mount path validation rejects traversal outside the mounted namespace.

## Uploads and downloads

- Files above the multipart threshold are split into immutable parts; the
  manifest is projected as one file and internal `part` messages are hidden.
- Resume requires the original file to verify against confirmed parts; a
  fingerprint mismatch starts over.
- Folder import collision policy: copy by default; **Merge matching folders**
  runs once and applies per-name decisions.
- Large-file resume applies to individual unencrypted uploads over 2 GB;
  encrypted and folder-import uploads do not resume this way.
- Downloads stage to a temporary path and publish transactionally; overwrite is
  refused without `--yes` (best-effort no-clobber).
- `cat` stages decrypted bytes in a private temporary file; a crash can leave
  plaintext there.
- Encrypted uploads require a known content length.

## Encryption

- Vault parameters are bounded before the expensive KDF; JSON is ≤ 1024 bytes
  and rejects unknown fields and trailing values.
- Wrong password and tampered key material both surface as a generic
  authentication failure; the hint cannot decrypt.
- The format authenticates chunks and truncation but not namespace/control
  metadata or whole-object binding to a filename.
- Personal-drive vault is distinct from the browsed drive: encrypted
  shared-drive reads are rejected before cache access; a cached rendition must
  not bypass this check.
- Master key copies are owned and cleared by consumers; clearing the service
  does not revoke copies already issued (best effort).
- Vault transition races: an unlocked session is per backend owner; the GUI and
  daemon cannot share it.

## Media and gallery

- Range reads: out-of-bounds ranges, expired leases and capability sessions
  fail explicitly; encrypted ranges validate the header and final chunk before
  publishing a reader.
- Gallery paging is keyset-based with a bounded cache; empty timeline renders an
  empty state.
- Playback position persists per file; media thumbnails show watched progress.
- External playback controls (audio track, subtitles, speed, picture fit,
  swipe seek, mobile brightness/volume) depend on the platform player; the
  Blood shell tracks state and the host plays.

## Mounted writes

- Writes stage ciphertext before Telegram commit; a journal records the intent
  so an interrupted commit is reconciled or cleaned up rather than retried
  blindly.
- WebDAV lock lifetime spans the upload; stale locks expire.
- macOS loopback `/etc/hosts` entry is added once with admin consent and
  preserved across mounts; conflicting mappings are refused.
- Windows drive letters default to `T:` and can be changed in Settings or
  `--windows-drive`.

## Backup

- Backup always encrypts and is personal-drive-only; it reuses the drive vault
  (prompts to create one if missing).
- It never deletes device originals; removing a source does not delete remote
  files.
- Queue state and confirmed uploads survive restarts.
- Mobile backup rejects resources > 4 GiB, requires free storage, and stops
  when the app process is terminated; no background scheduler.

## Shells

- Viewports < 720 logical points switch to the mobile shell.
- Dialogs trap focus and restore it on close.
- Locked vault blocks encrypted reads until the password is entered.

## CLI and daemon

- JSON output is one object; progress text is suppressed.
- `--non-interactive` never prompts; destructive actions need `--yes`.
- `--timeout` bounds an RPC after startup, not daemon startup.
- GUI/daemon conflict is reported instead of starting a second backend.
- Unsupported commands are exit code 2; missing auth/input is 3; not found 4;
  conflict/confirmation 5; timeout/unavailable 6.
