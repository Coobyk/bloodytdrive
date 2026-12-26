# 11 — Assets

## Status

All TDrive assets are MIT-licensed artwork and synthetic captures from this
repository. Nothing restricted is bundled. Blood draws its own UI from code
(fonts are fetched/loaded by `pkg/ui`); there are no game-style media packs.

## Spec screenshots (`assets/screenshots/`)

| File | What it shows | Redistribution |
| --- | --- | --- |
| `00-original-ui-reference.png` | Go/Wails reference UI with sample data | MIT, synthetic data |
| `01-main-drive.png` | Blood desktop shell, My Drive, row selection/action bar | MIT, synthetic data |
| `02-photos-folder.png` | Folder view with locked and normal files | MIT, synthetic data |
| `03-transfers.png` | Activity/transfers panel | MIT, synthetic data |
| `04-gallery.png` | Desktop photo gallery | MIT, synthetic data |
| `05-settings.png` | Desktop settings | MIT, synthetic data |
| `06-mobile-drive.png` | Mobile shell drive view | MIT, synthetic data |
| `07-mobile-gallery.png` | Mobile gallery (two-column) | MIT, synthetic data |
| `08-mobile-settings.png` | Mobile settings | MIT, synthetic data |

These are the parity references for layout, spacing, typography, colour, icon
and responsive checks.

## Repository assets (`assets/`)

| Asset | Use | Redistribution |
| --- | --- | --- |
| `icon.svg`, `icon.png` | App icon in docs | MIT |
| `banner*.svg`, `banner*.png`, `tdrive-banner*` (gif/mp4) | README/banner animation | MIT |
| `screenshot-gallery.png`, `screenshot-viewer.png`, `screenshot-unlock.png` | README screenshots (upstream app) | MIT |
| `tdrive-desktop-*.png`, `tdrive-mobile-*.png` | Design system references | MIT |
| `TDrive_Editable_SVG_Asset_Pack.zip` | Editable artwork | MIT |
| `Only_plan.png` | Planning artwork | MIT |

## Fixtures (`assets/fixtures/`)

There is no binary fixture corpus. Tests build synthetic drives, folders,
files, message headers and byte arrays in code. Small fixtures are generated per
test (TempDir/MemFs) so they stay deterministic and free of personal data.

## Media (`assets/media/`)

Not used by the Blood app. Playback formats (audio/video) are user files from
Telegram; the app ships no music, fonts or textures.

## Launch video (`launch-video/`)

Separate Remotion/HTML launch-video project with its own `package.json` and
media. Not part of the Blood app or its release artifacts; kept for
documentation/marketing.
