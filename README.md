# Zen Explorer

**Your browser. Your files. One workspace.**

A local-first Windows file manager inside Zen Browser, built as a Firefox WebExtension with a lightweight native Windows companion. Independent project; not affiliated with Zen Browser, Mozilla, or Microsoft.

![Version 1.0.1](https://img.shields.io/badge/version-1.0.1-7766aa) ![Windows](https://img.shields.io/badge/platform-Windows-3974bc) ![Status: private preview](https://img.shields.io/badge/status-private%20preview-orange) ![Architecture](https://img.shields.io/badge/architecture-JavaScript%20%2B%20C%23-565a63)

> Private release candidate. The extension is unsigned; public distribution and permanent installation are pending Mozilla review, licensing and further compatibility checks. Windows automated acceptance passed on v1.0.0; v1.0.1 has simulated frontend regression results and awaits its own native acceptance.

![Zen Explorer main interface with simulated files](docs/screenshots/ZenExplorer-preview.png)

## Features

- Browse drives, folders and pinned locations using browser tabs, a lazy folder tree, list/grid views and Zen split view.
- Native file management: unified Windows clipboard, copy/move, rename, batch rename, creation, recycle, eligible undo/redo and optional verified copies.
- Local folder search, recursive search and optional Everything integration.
- ZIP, TAR, GZIP and TAR.GZ extraction; additional formats through optional 7-Zip, subject to documented limits.
- File previews, file/folder comparisons, duplicate discovery, SHA-256 verification and folder sizes.
- Theme matching, adjustable appearance, compact dialogs, keyboard shortcuts and native shell actions.

<table><tr><td width="50%"><img src="docs/screenshots/ZenExplorer-copy-polished.png" alt="Copy destination dialog"></td><td width="50%"><img src="docs/screenshots/ZenExplorer-recycle-polished.png" alt="Recycle Bin dialog"></td></tr><tr><td>Compact transfer dialog</td><td>Integrated Recycle Bin</td></tr></table>

Screenshots use a simulated filesystem, not personal files. Native context menus and direct Recycle Bin restoration have documented limitations.

## Performance

Measured on one Windows machine using the v1.0.0 native acceptance suite (seven listing samples per scenario):

| Metric | Result |
|---|---:|
| Warm listing, 25 files | 3.31 ms |
| Warm listing, 1,200 files | 8.71 ms |
| Peak native helper working set | 35.64 MiB |
| Windows automated stages | 9/9 passed |

These are native request timings, not end-to-end browser rendering or total browser RAM. Small same-volume transfer benchmarks are cache-sensitive. See [benchmark evidence and methodology](docs/benchmarks/README.md) and [testing and validation](docs/TESTING.md).

No persistent native service, separate indexer, local web server or mandatory third-party runtime. Read-only native connections close after short idle periods; mutations use isolated connections. Everything and 7-Zip are optional external installations.

## Installation (private development preview)

Requirements: Windows, Windows .NET Framework 4.x compiler (4.8 recommended), Zen Browser. The manifest declares Firefox 128+; standard Firefox and other Windows configurations still require testing. No administrator access is required.

1. Extract the matching release ZIP or clone this repository.
2. Review the installer and native source, close existing Explorer tabs and finish transfers. Run `Install.cmd`.
3. In Zen, open `about:debugging#/runtime/this-firefox`, select **Load Temporary Add-on**, and choose `extension/manifest.json`.
4. Click the extension toolbar icon or press `Alt+Shift+E`. Pin the tab if desired.
5. Run `ReleaseCheck.cmd` on disposable test fixtures before using important data. Follow [manual checks](tests/FinalReleaseManual.md).

Temporary loading is required after browser restart. An unsigned XPI is not a permanent installation solution. Do not disable browser signature verification. See [installation and update guide](docs/INSTALLATION.md).

## Architecture

```mermaid
flowchart LR
  A[Zen / Firefox extension] <-->|Native messaging| B[Windows C# companion]
  B --> C[Windows filesystem and shell]
  B -. optional .-> D[Everything / 7-Zip]
```

- `extension/` — JavaScript, HTML, CSS and WebExtension manifest.
- `native/` — C# helper with Windows integration.
- `tests/` — native smoke tests, benchmarks and simulated UI tests.
- `docs/` — installation, development, testing, signing, benchmarks and synthetic screenshots.

## Privacy and security

The extension and helper implement no telemetry, advertising or remote upload service. Native messaging exchanges user-selected local file data, paths, metadata and clipboard information with the companion. Windows and other applications may have their own network behavior. See [privacy disclosure](PRIVACY.md) and [security policy](SECURITY.md). Filesystem access is powerful: test with disposable data and keep independent backups.

## Development and release

See [development instructions](docs/DEVELOPMENT.md), [changelog](CHANGELOG.md) and [signing guide](docs/SIGNING.md). The current code is preserved from the v1.0.1 source release; GitHub CI is newly configured and its results are not yet established. Report ordinary bugs using the issue tracker; use the private contact channel for security issues.

## Licensing

Private preview. No public redistribution license has been selected yet. The maintainer must approve a license and review third-party notices before making the repository public.
