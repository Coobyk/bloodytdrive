# TDrive specification

Source of truth for the Blood port of TDrive (`Coobyk/bloodytdrive`).

## Provenance

- Upstream source: [`jeetrex17/TDrive`](https://github.com/jeetrex17/TDrive) at
  commit `cb603c3e` and its parent history in this repository.
- Upstream license: MIT (`LICENSE`, Copyright (c) 2026 Jeetraj).
- Classification: open source with compatible terms. The port may read the Go
  reference directly; attribution and `LICENSE` are preserved.
- Destination: the same repository, where the Go backend at the repository
  root is kept as the behavioural reference and the Blood workspace lives in
  `blood/`.

## Scope

Full user-facing parity with the Go/Wails application: storage and
synchronisation, organisation, uploads and downloads, imports, preview and
streaming, photo/video backup, shared drives, WebDAV mounts, the CLI and the
native desktop/Android shells. Out of scope: macOS/iOS packaging, public cloud
hosting and any business model.

## Documents

| File | Contents |
| --- | --- |
| [01-overview.md](01-overview.md) | Problem, users, goals, non-goals |
| [02-features.md](02-features.md) | Feature matrix with inputs, outputs, errors, priority |
| [03-architecture.md](03-architecture.md) | Modules, data flow, state, dependencies |
| [04-data-and-formats.md](04-data-and-formats.md) | `TDX1` metadata, TDE1 encryption, SQLite projection, config |
| [05-interfaces.md](05-interfaces.md) | CLI, JSON contract, exit codes, UI screens |
| [06-user-flows.md](06-user-flows.md) | Step-by-step journeys with screenshots |
| [07-behavior-and-edge-cases.md](07-behavior-and-edge-cases.md) | Validation, errors, limits, quirks |
| [08-nonfunctional.md](08-nonfunctional.md) | Security, performance, platform, offline rules |
| [09-build-and-install.md](09-build-and-install.md) | Build, packaging, release layout |
| [10-parity-test-plan.md](10-parity-test-plan.md) | Concrete parity checks and acceptance criteria |
| [11-assets.md](11-assets.md) | Screenshots, fixtures and media inventory |

## Glossary

- **TDX1**: the small Telegram metadata-message format that records
  operations (files, folders, moves, renames, deletes, encryption config).
- **Projection**: the derived namespace (files, folders, dirents, revisions)
  rebuilt from the replay log.
- **Replay log**: first-seen record of each observed Telegram operation, kept
  for rebuilds and tamper evidence.
- **TDE1**: the read-only, chunked XChaCha20-Poly1305 content format.
- **Vault**: Argon2id-wrapped master key plus a key-check marker, held in
  memory while unlocked.
- **Drive**: either the private personal channel (**My Drive**) or a shared
  megagroup (**shared drive**).
- **Rendition**: a derived preview/thumbnail object stored next to a file.

## Open questions

- Which platforms ship from this repository's release workflow (Linux, Windows,
  Android) versus the upstream macOS/iOS packaging.
- Whether the Go reference tree is removed once parity is accepted, or retained
  permanently as documentation.
