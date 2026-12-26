# 04 — Data and formats

## Remote metadata: `TDX1`

Drive namespace operations are small Telegram messages. The first line is a
pipe-separated header; the optional remaining text is the human caption.

```text
TDX1|t=<op>|p=<parent>|n=<name>|sz=<bytes>|ts=<unix>
TDrive: <caption>
```

- Version prefix is always `TDX1`; `TDX1` messages are part of drive history and
  must not be edited in the Telegram client.
- Fields are `key=value`; names and paths are URL-encoded. Object ids are
  prefixed `f:` (file), `d:` (folder); parents are `""` for root or an object id.
- Op types (`t`): `f` (file upload), `mkdir`, `rename`, `move`, `rmdir`, `tomb`,
  `meta`, `encfg`, `part`, `manifest`, `fcommit`, `freplace`, `dcommit`,
  `relocate`, `trash`, `harddel`, `untrash`.
- Timestamps are clamped at `253402300799` (9999-12-31T23:59:59Z, SQLite bound).
- Malformed headers, unknown versions, unknown op types, bad object/parent ids
  are rejected and recorded as rejected ops rather than applied.

## Encryption: vault and TDE1

### Vault

- Password → Argon2id KEK; defaults 64 MiB, 3 iterations, 4 lanes; parser bounds
  memory 16–256 MiB, iterations 1–10, lanes 1–16, salt 16–64 bytes, key 32
  bytes, JSON ≤ 1024 bytes, unknown fields rejected.
- Wrapped master key envelope: `24-byte nonce | 32-byte ciphertext | 16-byte tag`
  (XChaCha20-Poly1305). Separate encrypted `tdrive-key-check-v1` marker verifies
  the unwrapped key. Wrong password and tampered material are not distinguished.
- Password change re-wraps the same master key; files are not re-encrypted.
- Vault config is published as an `encfg` op.

### TDE1 content format

Fixed 50-byte header, then per-chunk ciphertext + 16-byte tag:

| Offset | Bytes | Meaning |
| --- | ---: | --- |
| 0 | 4 | ASCII `TDE1` |
| 4 | 1 | Reserved flags, must be zero |
| 5 | 1 | Chunk size exponent, must be 16 (65,536 bytes) |
| 6 | 16 | Random file salt (HKDF-SHA256, info `tdrive/file/v1`) |
| 22 | 20 | Random nonce prefix |
| 42 | 8 | Plaintext size, unsigned little endian |

- Nonce = 20-byte prefix ‖ big-endian 32-bit chunk counter; bit 31 marks the
  final chunk.
- No additional authenticated data.
- Chunk count = `floor(L / C) + 1`; ciphertext = `50 + L + 16 * chunk count`.
- Empty files and exact multiples of 64 KiB end with an empty tagged final
  chunk (0 bytes → 66 bytes; 65,536 bytes → 65,618 bytes).
- Maximum plaintext `2^47 - 1` bytes. The header is validated structurally and
  the exact ciphertext length and final chunk are verified on open.

## Local persistence

- SQLite holds the projection: files, folders, revisions, dirents, renditions,
  `replay_log` (first-seen op, raw header, hash, actor), channel watermarks,
  mount journal and cleanup plans.
- The database is rebuildable from ordered Telegram history through the
  projector; deleting it loses first-seen evidence, not remote state.
- Mount journal and cleanup plans outlive crashes until reconciled.
- Local files: `imp_config.json` (Telegram API id/hash), `session.json`,
  `config.json` (personal channel), `tdrive.db`, `photo-backup.db`, `cli.json`,
  `daemon.log`, `backend.lock` in the OS config directory
  (`~/Library/Application Support/TDrive`, `~/.config/TDrive`,
  `%AppData%\TDrive`). Unix daemon socket under `$XDG_RUNTIME_DIR` or
  `/tmp/tdrive-<uid>`; Windows uses a per-user named pipe.

## Limits and constants

| Limit | Value |
| --- | --- |
| TDE1 chunk size | 65,536 bytes |
| TDE1 max plaintext | `2^47 - 1` bytes |
| Multipart threshold | 2 GB (files split into immutable Telegram parts) |
| Mobile backup resource | Rejects > 4 GiB |
| Windows WebDAV default file limit | 50,000,000 bytes (OS setting) |
| Backup destination | `Photo backup/<device>/<source>` |

## Configuration and defaults

- API credentials are user-provided per device; no shared credential ships.
- Themes: light/dark; desktop preference persisted locally.
- Vault hint is optional and cannot decrypt content.
