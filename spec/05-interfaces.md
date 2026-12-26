# 05 — Interfaces

## CLI

Binary: `tdrive` (the Blood CLI is `tdrive_cli.main`). Most commands auto-start
a local daemon that keeps the Telegram connection, sync state and unlocked
vault key warm; the GUI and the daemon cannot own the backend at the same time.

Offline commands need no daemon or connection:

- `tdrive version [--json]`
- `tdrive commands --json` — authoritative command/flag/mutation manifest
- `tdrive help [command]`

Commands:

- Account: `setup --api-id ID --api-hash-stdin`, `login <phone>`,
  `whoami`, `logout`, `unlock`
- Drives: `drives`, `drive use <name|id>`, `drive create`, `drive link`,
  `drive join`, `drive requests`, `drive approve`, `drive deny`, `drive leave`
- Files: `ls [-l]`, `mkdir [-p]`, `put [--extract]`, `get`, `cat`, `mv`, `rm
  [-r] [--yes]`, `search`
- State: `sync`, `rebuild [--yes]`
- Mount: `mount [--windows-drive X] [--password-stdin] [--non-interactive]`,
  `mount status`, `mount stop`
- Common flags: `--json` / `--output json`, `--drive-id`, `--non-interactive`,
  `--yes`, `--password-stdin`, `--timeout 30s`

Rules:

- Folder/archive imports require an existing destination folder; single-file
  uploads may create or rename the final path.
- Drive-scoped JSON commands require `--drive-id` and canonical absolute paths
  and do not change the daemon's active drive or working directory.
- Interactive login is still required; setup is text-only. `--json` rejects
  unsupported commands.

## JSON contract

Success (stdout, one object):

```json
{"schema_version":1,"ok":true,"command":"ls","data":{}}
```

Error (stderr, one object):

```json
{"schema_version":1,"ok":false,"error":{"code":"not_found","message":"...","retryable":false,"hint":"..."}}
```

No progress text accompanies JSON output. Branch on `error.code`; do not parse
messages. `--non-interactive` never prompts; vault unlock requires
`--password-stdin`. JSON `rm` and `rebuild` require `--yes`. JSON `put` accepts
one regular file; JSON `get` requires an explicit local path and refuses to
overwrite without `--yes` (best-effort, not atomic). `cat` emits raw bytes and
does not support JSON; it verifies downloads in a private temporary file first.

## Exit codes

| Code | Meaning |
| ---: | --- |
| 0 | Success |
| 1 | Other operation failure |
| 2 | Invalid or unsupported command |
| 3 | Required input or authentication |
| 4 | Not found |
| 5 | Conflict or required confirmation |
| 6 | Timeout or unavailability |

## Desktop UI

Native Blood `pkg/ui` window (no browser). Screens: **Startup**, **Sign in**,
**Vault unlock**, and **Main** with:

- Sidebar: My Drive, Photos (gallery), Media, Trash, shared drives, new shared
  drive, join with link, Settings, storage usage.
- Browser: breadcrumb path, search, Activity badge, refresh, New folder,
  Upload, row/list with per-row actions, selection action bar
  (Preview/Rename/Delete), drag-and-drop import, details pane.
- Gallery: timeline sections by month, three-column grid (mobile: two-column),
  previews, video badges.
- Activity: transfers with progress, speed, cancel/retry.
- Settings: account, theme, vault, mount, backup.
- Dialogs: rename, delete confirmation, new folder, move, preview.
- Keyboard: see README "Desktop keyboard navigation" (Alt/Cmd+Up, Alt+Left/
  Right, Ctrl/Cmd+L, Ctrl/Cmd+F, F5, Ctrl/Cmd+A, arrows, Space, Enter, F2,
  Delete, Menu/Shift+F10).
- Responsive: viewports narrower than 720 logical points switch automatically
  to the mobile shell (compact top bar, full-width search, 62-point rows,
  two-column gallery, Activity and Settings tabs, bottom tab bar).

## Android

`android.app.NativeActivity` with `android:hasCode="false"`, `ui.android`
C host, `libtdrive.so` cdylib, arm64-v8a. Manual updates: newer APK installs
over the existing signed release.

## Events and errors

- Live updates flow from Telegram activity into the projection and the UI
  (`tdrive_ui.live` publishes login, drive, listing, gallery, search events).
- User-facing errors map to the error codes above; dialogs keep focus and
  restore it on close.
