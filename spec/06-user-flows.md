# 06 — User flows

Each flow lists the observable steps and the expected result. Screenshots live
in [`assets/screenshots/`](assets/screenshots/) and show the Blood shell with
synthetic sample data; `00-original-ui-reference.png` is the Go/Wails
reference.

## 1. Onboarding and sign-in

1. Launch the app (desktop or mobile).
2. Enter the Telegram **API ID** and **API hash** from my.telegram.org.
3. Enter phone number, then the login code, then the 2FA password if enabled.
4. If a vault exists on the drive, the vault-unlock screen appears.
5. Select the channel for **My Drive** or create an empty drive.

Expected: the main browser opens on the drive root; empty drives show an empty
state with New folder / Upload actions. "Verify identity", "Two-Factor Auth"
and "Encrypted file unlock" screens are part of the reference flow.

## 2. Browse and organise

1. Open **My Drive** — folder and file rows with size and modified columns
   ([01-main-drive.png](assets/screenshots/01-main-drive.png)).
2. Open a folder, navigate with breadcrumbs, back/forward, Alt/Cmd+Up.
3. Search with Ctrl/Cmd+F; results filter the current drive.
4. Select a row → action bar (Preview / Rename / Delete) or row `...` menu.
5. Rename with F2, delete with Delete (confirmation dialog), move through the
   Move dialog, create a folder with New folder.
6. Changes appear locally immediately and sync from the `TDX1` op.

Expected: folder contents update in place; locked files show a lock badge and
unlock when previewed ([02-photos-folder.png](assets/screenshots/02-photos-folder.png)).

## 3. Upload and transfer

1. Click **Upload** or drop files/folders onto the window, or `tdrive put`.
2. Transfers appear in **Activity** ([03-transfers.png](assets/screenshots/03-transfers.png))
   with per-item progress, speed, retry and cancel.
3. Large files are split into Telegram parts and shown as one file.
4. Import archives with `put --extract`; imports require an existing
   destination folder.

Expected: on completion the file appears in the target folder; interrupted
uploads resume from confirmed parts and verify the original first.

## 4. Gallery and preview

1. Click **Photos** in the sidebar — timeline grouped by month
   ([04-gallery.png](assets/screenshots/04-gallery.png)).
2. Click a thumbnail → preview.
3. Encrypted items prompt for the vault password once, then stream decrypted
   content.

Expected: keyset-paged timeline; grid reflows for the mobile shell
([07-mobile-gallery.png](assets/screenshots/07-mobile-gallery.png)).

## 5. Settings and sharing

1. Open **Settings** ([05-settings.png](assets/screenshots/05-settings.png),
   [08-mobile-settings.png](assets/screenshots/08-mobile-settings.png)).
2. Create a shared drive (**New shared drive**), create an invite link
   (instant or approval-required), join with a link, approve/deny requests,
   leave a drive.
3. Photo & video backup picks device folders and uploads encrypted files under
   `Photo backup/<device>/<source>`.

Expected: shared drives show under "Shared with me"; membership and uploader
attribution render.

## 6. CLI session

1. `tdrive version --json`, `tdrive commands --json` (offline).
2. `tdrive setup --api-id ID --api-hash-stdin`, `tdrive login <phone>`.
3. `tdrive drives`, `tdrive drive use <id>`, `tdrive ls -l`.
4. `tdrive put file /Photos/file`, `tdrive get /Photos/file .`,
   `tdrive mv`, `tdrive rm -r`, `tdrive sync`, `tdrive rebuild --yes`.
5. Scripted use: pass `--drive-id`, `--json`, `--non-interactive`, `--yes` as
   required; branch on exit code and `error.code`.

Expected: one JSON object per command, no progress text; daemon conflict is
reported when the GUI owns the backend.

## 7. Mount

1. `tdrive mount` or the in-app **Mount** action.
2. Provide the vault password if the drive is encrypted and locked.
3. Use the OS file manager (macOS Finder, Windows `T:` letter, Linux GVfs).

Expected: personal drive is read/write with journaled writes; shared drives
mount read-only. `tdrive mount status` / `mount stop` work as documented.

## 8. Android

1. Install the signed arm64 APK.
2. Sign in, browse the mobile shell (bottom tab bar, search, two-column
   gallery), upload/preview/download.
3. Backup from permitted device folders.

Expected: the same API/state contract as desktop with the sanitized mobile
layout ([06-mobile-drive.png](assets/screenshots/06-mobile-drive.png)).
