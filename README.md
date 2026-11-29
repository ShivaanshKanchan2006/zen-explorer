# Zen Explorer

**A Windows file manager, built into your browser workspace.**

Zen Explorer brings local file management into Zen Browser through a Firefox WebExtension and a lightweight Windows companion. Browse your drives, organize files, search your computer, inspect documents, manage archives and verify file integrity without constantly switching to Windows Explorer.

![Version 1.1.0](https://img.shields.io/badge/version-1.1.0-7766aa) ![Windows](https://img.shields.io/badge/platform-Windows-3974bc) ![JavaScript + C#](https://img.shields.io/badge/architecture-JavaScript%20%2B%20C%23-565a63) [![License: MIT](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE) ![Release candidate](https://img.shields.io/badge/status-release%20candidate-orange)

![Zen Explorer workspace with file browser and details panel](docs/screenshots/ZenExplorer-preview.png)

## Why Zen Explorer?

- **Browser-native workflow:** Open folders in ordinary browser tabs and use Zen's split view alongside websites, documents and development tools.
- **Real filesystem operations:** Work with local Windows files through a native companion, rather than a read-only browser directory viewer.
- **Integrated utilities:** Search, archive, preview, compare and verify files without installing a separate application for every task.
- **Local-first design:** No telemetry, cloud storage requirement, resident helper service or additional filesystem indexer.
- **Guided setup:** A missing or incompatible companion opens a focused setup screen with a release link and connection retry. No automatic downloads or updater service.

## Features

### File browsing and navigation

- Browse local drives, connected removable storage and the standard Windows user folders from **This PC**.
- Expand folders on demand in the directory tree; pin frequently used locations and optionally remember recent folders.
- Open folders in new Zen tabs, including multiple selected folders at once. Use typed paths, breadcrumbs, parent navigation and back/forward history.
- Switch between Details and Grid views, with sorting by name, date, type or size; filter hidden items and file/folder types.
- Navigate paged listings and select multiple items with checkboxes, keyboard shortcuts, selection inversion or wildcard filename patterns on the current page.
- Copy full file and folder paths to the system clipboard.

### Native file management

- Create files and folders, rename items, and batch rename with numbered names, preserved extensions and a preview before applying changes.
- Cut, copy and paste files using the **Windows system clipboard**, interoperable with Windows Explorer and other Zen Explorer tabs.
- Copy or move selected items directly to a destination, using shortcuts, an absolute path or the native Windows folder picker without replacing clipboard contents.
- Monitor transfer progress, throughput and estimated time remaining where byte-level progress is available. Cancel supported active transfers or stop a batch after the current item.
- Choose Skip existing or Keep both when destinations conflict; no automatic overwrite.
- Import individual files dropped from external applications (up to 20 files, 128 MiB per file).
- Undo and redo eligible operations, with a tab-local activity history.

### Search and discovery

| Search mode | Scope |
| --- | --- |
| This folder | Filter the current directory |
| This folder + subfolders | Recursive local search |
| Everything | Fast indexed filename/path search using the optional Everything ES integration |

Filter search results by item type, sort them, copy their paths and open their containing folders.

### Previews and file inspection

- Inspect file metadata and calculate folder sizes from the Details panel.
- Preview supported images, plain text, source code and configuration files.
- Search within loaded text previews, toggle wrapping and copy preview text.
- Inspect formatted JSON and CSV where the loaded content permits it.
- Extract readable text from DOCX, PPTX and XLSX documents without launching Office.
- Browse ZIP contents, and supported additional archive contents with 7-Zip.
- Request Windows shell thumbnails where an appropriate preview provider is installed.
- Open supported media and PDFs in Zen or launch the associated Windows application.

Office previews are bounded text extraction, not full document rendering. Preview support depends on file type, size and available shell providers.

### Archive management

| Format | Supported operations |
| --- | --- |
| ZIP | Create, extract and list contents |
| TAR (standard USTAR) | Extract |
| GZIP, TAR.GZ / TGZ | Decompress or extract |
| 7Z, RAR | Extract and list with optional 7-Zip |
| XZ, BZIP2 | Decompress with optional 7-Zip |

Create ZIP archives directly from selected files and folders. Test supported archive integrity or open archives in 7-Zip when it is installed. Supported extraction operations use staging and reject unsafe archive paths; format and size limits apply.

### File comparison and integrity

- **Verified copying:** Optionally compare SHA-256 hashes of source and staged file contents before finalizing a copy.
- **Checksums:** Calculate, copy and verify SHA-256 values against expected hashes.
- **File comparison:** Compare two files by their contents.
- **Folder comparison:** Compare two directory trees and identify missing or differing files.
- **Duplicate discovery:** Scan a folder and its subfolders for matching non-empty file contents; review results and navigate to their locations.
- **File attributes:** Inspect and change supported hidden/read-only flags on ordinary files.

These utilities compare main file contents, not every Windows security attribute, alternate stream or filesystem metadata field. Duplicate discovery and comparisons have scan limits.

### Windows integration

- Use the native clipboard, Windows folder picker and default file associations.
- Open files with another application, show items in Windows Explorer and open native Properties dialogs.
- Access the classic Windows shell context menu (experimental).
- Browse and filter the Windows Recycle Bin, inspect original locations and restore eligible items (experimental).
- Create Windows shortcuts and open PowerShell in a selected folder; no commands are executed automatically.

<table>
<tr>
<td width="50%"><a href="docs/screenshots/ZenExplorer-context-menu.png"><img src="docs/screenshots/ZenExplorer-context-menu.png" alt="Context-sensitive file management and Windows integration"></a></td>
<td width="50%"><a href="docs/screenshots/ZenExplorer-recycle-polished.png"><img src="docs/screenshots/ZenExplorer-recycle-polished.png" alt="Browse deleted files and their original locations"></a></td>
</tr>
<tr><td><strong>File actions and shell integration</strong></td><td><strong>Windows Recycle Bin access</strong></td></tr>
</table>

### Browser integration and customization

- Follow the browser's exposed theme colors, or choose light/dark mode and override accent, background, panel and text colors.
- Customize display density, folder colors, corner style, image thumbnails, Windows file-type icons and selection checkboxes.
- Use a collapsible navigation sidebar and an adaptive layout in narrow browser windows and Zen split view.
- Choose manual, live-notification or periodic folder refresh. Changes made in another Explorer tab can invalidate the current listing without forced background polling.
- Export and import settings and pinned folders; recent history is excluded from the backup.

[Split-view screenshot](docs/screenshots/ZenExplorer-long-pins-split.png) · [Appearance settings](docs/screenshots/ZenExplorer-settings.png)

All screenshots use a simulated filesystem.

## Performance

Zen Explorer uses a small on-demand native helper rather than a permanent background service. Short-lived read-only connections reuse the helper for navigation, then close automatically. Write operations use isolated connections. Folder paging, lazy tree expansion and bounded previews limit unnecessary work.

The following native helper measurements come from the v1.0.1 Windows acceptance run on one machine.

| Benchmark | Cold request | Warm request |
| --- | ---: | ---: |
| Listing 25 files | 107.71 ms | 4.43 ms |
| Listing 1,200 files | 116.29 ms | 8.36 ms |

| Additional measurement | Result |
| --- | ---: |
| Peak helper working set | 35.61 MiB |
| Ordinary copy, mean throughput | 270.44 MiB/s |
| SHA-256 verified copy, mean throughput | 175.84 MiB/s |
| Windows automated validation | 9/9 stages passed |

Listing results are native request times, not total browser rendering latency. Copy tests used small 32 MiB same-volume files and are cache-sensitive; memory figures exclude the browser. v1.1.0 changes the protocol and distribution paths and has not yet been benchmarked on Windows.

[Raw benchmark data and methodology](docs/benchmarks/README.md) · [Testing and validation](docs/TESTING.md)

## Installation

> **Public source candidate (v1.1.0).** Submitted to Mozilla Add-ons for review by the maintainer. Approval and signed installation have not been verified. Use disposable files for testing. A production companion download is not yet published.

- [Exact submitted candidate source](https://github.com/ShivaanshKanchan2006/zen-explorer/tree/207ccede24a5929db21d9774ff8904ab23723445)
- [Expanded acceptance CI run #16 and temporary build artifact](https://github.com/ShivaanshKanchan2006/zen-explorer/actions/runs/46306509204)
- [Report an issue](../../issues) · [Release status](docs/RELEASE-READINESS.md)

### Requirements

- Windows with .NET Framework 4.8 recommended. The precompiled companion installer requires no C# compiler; source installation still does.
- Zen Browser. The manifest requires Firefox 140+ and its built-in data consent support (also required in Zen); real Firefox and Zen 1.25b native-messaging smoke tests passed in CI; the maintainer reports passing all seven interactive desktop checks. Signed-installation testing remains pending.
- Optional: [Everything](https://www.voidtools.com/) and its ES command-line utility for indexed search; [7-Zip](https://www.7-zip.org/) for additional archive operations.

### Getting started

1. For v1.1.0 testing, download the source archive from the exact candidate commit linked above, or clone the repository and check out that commit. The GitHub Actions artifact is temporary and may require a GitHub account; a permanent release is not yet available.
2. Review the native source and installer. Close existing Explorer tabs and finish active transfers. Once the candidate CI build is verified, use the precompiled `ZenExplorer-Companion-v1.1.0.exe`; for source installation use `Install.cmd`.
3. Open `about:debugging#/runtime/this-firefox` in Zen and select **Load Temporary Add-on**.
4. Choose `extension/manifest.json`.
5. Click the extension toolbar icon or press `Alt+Shift+E` to open Zen Explorer.

No administrator access is required. The temporary extension must be loaded again after restarting the browser. The companion must implement protocol 1 / `core-v1`; v1.0.1 helpers need a one-time upgrade. Later compatible builds need not match the extension version. Do not disable signature verification. See [protocol compatibility](docs/PROTOCOL.md).

Run `ReleaseCheck.cmd` on disposable test fixtures before working with important files. See the [installation, upgrade and removal guide](docs/INSTALLATION.md) for details.

## Keyboard shortcuts

| Shortcut | Action |
| --- | --- |
| Alt+Shift+E | Open Zen Explorer |
| Alt+Left / Alt+Right | Back / forward |
| Alt+Up | Parent folder |
| Ctrl+B | Toggle navigation |
| F5 | Refresh |
| Ctrl+X / Ctrl+C / Ctrl+V | Cut / copy / paste |
| Ctrl+Shift+C | Copy selected paths as text |
| Ctrl+A | Select current page |
| F2 | Rename / batch rename where available |
| Delete | Recycle selected items |
| Ctrl+Z / Ctrl+Y | Undo / redo eligible operations |
| Space | Details and preview |
| Alt+Enter | Windows Properties |

## Architecture

```mermaid
flowchart LR
  A[Zen / Firefox WebExtension] <-->|Native messaging| B[On-demand C# companion]
  B --> C[Windows filesystem and shell]
  B -. optional .-> D[Everything ES]
  B -. optional .-> E[7-Zip]
```

The frontend is vanilla JavaScript, HTML and CSS, with no frontend build step. The C# companion handles filesystem operations and native Windows integration under the current user's privileges. No local HTTP server is required.

| Directory | Contents |
| --- | --- |
| `extension/` | WebExtension UI, background script, styles and manifest |
| `native/` | Windows companion source |
| `tests/` | Native smoke tests, benchmarks, simulated UI tests and manual acceptance |
| `docs/` | Installation, development, testing, signing and benchmark evidence |
| `installer/` | Companion build, per-user installer and reproducible source/XPI packaging |

## Privacy, safety and limitations

The extension and companion implement no telemetry, advertisements or remote file upload service. Native messaging exchanges local file paths, contents, metadata and clipboard information with the installed companion. Windows and other applications may have their own network behavior.

Filesystem access is powerful. Transfers, conflict handling, staged writes and eligible undo operations reduce risk, but cannot replace independent backups.

Current limitations:

- Regular filesystem items on supported absolute Windows drive paths; UNC/network namespace paths and virtual shell items are not supported.
- Native outbound drag-and-drop and folder drag-in are not supported. Use the Windows clipboard instead.
- Active cancellation of cross-drive folder moves and cross-drive move undo are not supported.
- Undo is operation-specific; recycling or restoring an item is not a general-purpose backup mechanism.
- Native classic context menus, shell thumbnails and eligible Recycle Bin restoration depend on Windows behavior.
- Archive, search and preview limits apply; Office previews do not reproduce original layouts.

See [privacy disclosure](PRIVACY.md) and [security policy](SECURITY.md).

## Development and validation

- [Development guide](docs/DEVELOPMENT.md)
- [Testing and validation](docs/TESTING.md)
- [Manual Windows acceptance](tests/FinalReleaseManual.md)
- [Changelog](CHANGELOG.md)
- [Signing guide](docs/SIGNING.md)
- [Contributing](CONTRIBUTING.md)

v1.0.0 and v1.0.1 passed all nine native Windows acceptance stages. v1.1.0 passed the mocked UI checks, Windows build, install/repair/uninstall, nine native stages and a real Firefox integration smoke test in [CI run #10](../../actions/runs/46194310048). [CI run #12](../../actions/runs/46298121356) also passed for the submitted data-declaration revision, including native integration and package checks. [CI run #16](../../actions/runs/46306509204) passed upgrade, clipboard, cross-volume and real Zen 1.25b smoke tests. The maintainer reports passing all seven interactive desktop checks. Signed-installation acceptance remains pending. See [release readiness](docs/RELEASE-READINESS.md).

## License and project status

Zen Explorer is an independent project and is not affiliated with Zen Browser, Mozilla or Microsoft. MIT is the maintainer-approved license for original Zen Explorer contributions, subject to final provenance and third-party review. See [LICENSE](LICENSE) and [third-party notices](THIRD_PARTY_NOTICES.md). The source repository is public. Mozilla review, signed-installation acceptance and production binary publication remain pending.
