# 01 — Overview

## Problem

People who use Telegram channels as free cloud storage get attachments, search
and lifecycle quirks instead of a filesystem. TDrive turns a private Telegram
channel (and optionally shared megagroups) into a file manager: a stable
namespace of folders and files on top of immutable Telegram documents and
small metadata messages.

## Target users

- Individuals who keep a personal archive in a private Telegram channel
  ("My Drive") and want a desktop, mobile or CLI interface over it.
- Small groups sharing a megagroup-backed drive.
- Script authors automating uploads, downloads, imports and mounts.

## Main capabilities

- Private **My Drive** plus **shared drives**.
- Folders, rename, move, delete, trash/restore/hard delete, search.
- Multi-GB files split into immutable Telegram parts and presented as one file.
- Uploads, folder/archive imports, downloads, retries and recovery.
- Photo/video gallery, previews, streaming including encrypted media.
- Encrypted photo/video backup from device folders.
- Client-side encryption (vault + TDE1 chunks) for personal-drive contents.
- Shared-drive invites, join requests and membership.
- WebDAV mounts (read/write personal, read-only shared) with write journal.
- CLI with JSON output, exit codes and a daemon.
- Native desktop (Blood `pkg/ui`) and Android (NativeActivity) shells.

## Goals

- Preserve the remote format (`TDX1` messages, TDE1 layout) so existing
  drives work unchanged across Go and Blood clients.
- Keep Telegram as the only source of truth; SQLite is rebuildable.
- Preserve account/channel scoping across async work, caches and persistence.

## Non-goals

- Replacing Telegram or securing metadata; file names, sizes and operational
  metadata remain visible in Telegram.
- Synchronising arbitrary Telegram chat attachments into the namespace.
- Cross-device backup deduplication.
- Providing a web or browser UI (removed; the shells are native Blood).
- Public cloud service, billing or accounts.
