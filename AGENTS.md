# TDrive agent guide

TDrive is a Telegram-backed file manager for desktop, Android and iOS, written
in Blood. There is no browser or web UI: the desktop and mobile shells are
native Blood (`pkg/ui` and `ui.android`).

The Blood workspace lives in [blood/](blood/README.md). The Go backend at the
repository root is the behavioural reference for the Blood rewrite.

Read [blood/README.md](blood/README.md) for the workspace layout and build
commands, and [blood/CONTRACT.md](blood/CONTRACT.md) for the workstream rules.

## Layout

| Area | Location |
| --- | --- |
| Blood workspace | `blood/packages/*` |
| Native desktop UI | `blood/packages/tdrive_ui` |
| Native Android host | `blood/packages/tdrive_android` |
| Blood CLI | `blood/packages/tdrive_cli` |
| Shared domain model | `blood/packages/core` |
| Go backend reference | `backend/`, `cmd/` |
| Architecture notes | `docs/architecture/` |

## Commands

Run Blood commands from `blood/`:

| Purpose | Command |
| --- | --- |
| Blood tests | `blood test --all-reaching` |
| Blood check | `blood check --all-errors` |
| Blood CLI | `blood build tdrive_cli.main -o /tmp/tdrive` |
| Blood desktop UI | `blood build tdrive_ui.main -o /tmp/tdrive-ui` |
| Go tests | `go test ./cmd/... ./backend/...` |
| Go analysis | `go vet ./cmd/... ./backend/...` |

The Blood toolchain for this checkout is `0.0.20`; set `PATH` to the toolchain
as described in [blood/README.md](blood/README.md).

## Working scope

- Inspect the current branch, working tree and relevant code before editing.
  Preserve existing user changes and work belonging to other agents.
- Describe behavior implemented in this checkout. Planning documents are not
  proof of shipped behavior.
- Follow the requested scope. A request to investigate, review or plan does
  not authorize implementation.
- Preserve account and channel scoping across asynchronous operations, caches
  and persistence. Never let a drive switch redirect an in-flight operation.
- Preserve encryption formats, key ownership and zeroing behavior. Never log
  credentials, session material, passwords, keys or decrypted user content.
- Validate paths, identifiers and permissions at service boundaries.

## Verification

- Start with checks that exercise the changed behavior. Extend existing focused
  tests where practical.
- Use `.github/workflows/ci.yml` as the source for CI validation.
- Keep verification results in the work summary.
