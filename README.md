# Zen Explorer

> **Current release status:** This default branch contains the older v1.0.1 development snapshot. The v1.1.0 extension has been submitted to Mozilla Add-ons; review and final Windows/Zen acceptance are pending. For the matching companion source and setup instructions, use the [v1.1.0 release candidate](https://github.com/ShivaanshKanchan2006/zen-explorer/tree/release/v1.1.0) and its [exact submitted source](https://github.com/ShivaanshKanchan2006/zen-explorer/tree/207ccede24a5929db21d9774ff8904ab23723445). [CI run #12](https://github.com/ShivaanshKanchan2006/zen-explorer/actions/runs/46298121356) passed; its temporary artifact is not a permanent public release. Do not install the older helper for v1.1.0.

**A Windows file manager, built into your browser workspace.**

Zen Explorer brings local file management into Zen Browser through a Firefox WebExtension and a lightweight Windows companion. Browse your drives, organize files, search your computer, inspect documents, manage archives and verify file integrity without constantly switching to Windows Explorer.

![Version 1.0.1](https://img.shields.io/badge/version-1.0.1-7766aa) ![Windows](https://img.shields.io/badge/platform-Windows-3974bc) ![JavaScript + C#](https://img.shields.io/badge/architecture-JavaScript%20%2B%20C%23-565a63) ![Public source](https://img.shields.io/badge/status-public%20source-orange)

![Zen Explorer workspace with file browser and details panel](docs/screenshots/ZenExplorer-preview.png)

## Why Zen Explorer?

- **Browser-native workflow:** Open folders in ordinary browser tabs and use Zen's split view alongside websites, documents and development tools.
- **Real filesystem operations:** Work with local Windows files through a native companion, rather than a read-only browser directory viewer.
- **Integrated utilities:** Search, archive, preview, compare and verify files without installing a separate application for every task.
- **Local-first design:** No telemetry, cloud storage requirement, resident helper service or additional filesystem indexer.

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

The following native helper measurements come from the v1.0.0 Windows acceptance run on one machine.

| Benchmark | Cold request | Warm request |
| --- | ---: | ---: |
| Listing 25 files | 107.57 ms | 3.31 ms |
| Listing 1,200 files | 112.14 ms | 8.71 ms |

| Additional measurement | Result |
| --- | ---: |
| Peak helper working set | 35.64 MiB |
| Ordinary copy, mean throughput | 275.94 MiB/s |
| SHA-256 verified copy, mean throughput | 183.09 MiB/s |
| Windows automated validation | 9/9 stages passed |

Listing results are native request times, not total browser rendering latency. Copy tests used small 32 MiB same-volume files and are cache-sensitive; memory figures exclude the browser. v1.0.1 retains the native operation logic except its version constant, but has not been independently benchmarked here.

[Raw benchmark data and methodology](docs/benchmarks/README.md) · [Testing and validation](docs/TESTING.md)

## Installation

> **Older development snapshot (v1.0.1).** The instructions below are for this branch only. For the submitted v1.1.0 candidate follow the link above.

### Requirements

- Windows with the .NET Framework 4.x C# compiler (4.8 recommended).
- Zen Browser. The manifest declares Firefox 128+ compatibility; standard Firefox still requires dedicated acceptance testing.
- Optional: [Everything](https://www.voidtools.com/) and its ES command-line utility for indexed search; [7-Zip](https://www.7-zip.org/) for additional archive operations.

### Getting started

1. Clone or download this branch only if you intend to test v1.0.1. The permanent v1.1.0 release is not yet published.
2. Review the native source and installer. Close existing Explorer tabs and finish active transfers, then run `Install.cmd` to install the current-user Windows companion.
3. Open `about:debugging#/runtime/this-firefox` in Zen and select **Load Temporary Add-on**.
4. Choose `extension/manifest.json`.
5. Click the extension toolbar icon or press `Alt+Shift+E` to open Zen Explorer.

No administrator access is required. The temporary extension must be loaded again after restarting the browser. Keep the extension and helper versions matched, and do not disable signature verification.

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

v1.0.0 passed all nine native Windows acceptance stages. v1.0.1 passed the simulated frontend regression suite and still awaits matching Windows and real-browser acceptance. GitHub Actions performs static source checks, not full Windows or browser integration tests.

## License and project status

Zen Explorer is an independent project and is not affiliated with Zen Browser, Mozilla or Microsoft. The maintainer selected MIT for original Zen Explorer contributions, subject to provenance and third-party review. See [LICENSE](LICENSE) and [third-party notices](THIRD_PARTY_NOTICES.md). The repository is public; production binary distribution and Mozilla signing remain pending.
