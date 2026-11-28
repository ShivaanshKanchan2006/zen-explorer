# Zen Explorer

**Your browser. Your files. One workspace.**

A local-first Windows file manager inside Zen Browser, built as a Firefox WebExtension with a lightweight native Windows companion. Independent project; not affiliated with Zen Browser, Mozilla, or Microsoft.

![Version 1.0.1](https://img.shields.io/badge/version-1.0.1-7766aa) ![Windows](https://img.shields.io/badge/platform-Windows-3974bc) ![Status: private preview](https://img.shields.io/badge/status-private%20preview-orange)

> Private staging repository. The complete v1.0.1 source and screenshots are prepared in the release kit but have not yet been imported. The extension is unsigned. Public distribution and permanent installation are pending Mozilla review, licensing and further compatibility checks.

## Features

- Browse drives, folders and pinned locations using browser tabs, a lazy folder tree, list/grid views and Zen split view.
- Native file management: unified Windows clipboard, copy/move, rename, batch rename, creation, recycle, eligible undo/redo and optional verified copies.
- Local folder search, recursive search and optional Everything integration.
- ZIP, TAR, GZIP and TAR.GZ extraction; additional formats through optional 7-Zip, subject to documented limits.
- File previews, file/folder comparisons, duplicate discovery, SHA-256 verification and folder sizes.
- Theme matching, adjustable appearance, compact dialogs, keyboard shortcuts and native shell actions.

## Performance

Measured on one Windows machine using the v1.0.0 native acceptance suite (seven listing samples per scenario):

| Metric | Result |
|---|---:|
| Warm listing, 25 files | 3.31 ms |
| Warm listing, 1,200 files | 8.71 ms |
| Peak native helper working set | 35.64 MiB |
| Windows automated stages | 9/9 passed |

These are native request timings, not end-to-end browser rendering or total browser RAM. Small same-volume transfer benchmarks are cache-sensitive. See [benchmark methodology](docs/benchmarks/README.md).

No persistent native service, separate indexer, local web server or mandatory third-party runtime. Read-only native connections close after short idle periods; mutations use isolated connections. Everything and 7-Zip are optional external installations.

## Architecture

```mermaid
flowchart LR
  A[Zen / Firefox extension] <-->|Native messaging| B[Windows C# companion]
  B --> C[Windows filesystem and shell]
  B -. optional .-> D[Everything / 7-Zip]
```

## Release status

Windows automated acceptance passed on v1.0.0; v1.0.1 has simulated frontend regression results and awaits matching native acceptance. See [changelog](CHANGELOG.md), [privacy disclosure](PRIVACY.md) and [security policy](SECURITY.md).

Private preview. No public redistribution license has been selected yet. Do not change visibility before maintainer approval and the public-release review.
