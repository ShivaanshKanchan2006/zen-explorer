<p align="center">
  <img src="extension/icon.svg" width="88" height="88" alt="Zen Explorer folder icon">
</p>

<h1 align="center">Zen Explorer</h1>

<p align="center"><strong>Your Windows files, right inside your browser workspace.</strong></p>

<p align="center">
  <a href="https://github.com/ShivaanshKanchan2006/zen-explorer/actions/workflows/source-checks.yml"><img src="https://github.com/ShivaanshKanchan2006/zen-explorer/actions/workflows/source-checks.yml/badge.svg?branch=main" alt="Source and release checks"></a>
  <img src="https://img.shields.io/badge/version-1.1.0-7766aa" alt="Source version 1.1.0">
  <img src="https://img.shields.io/badge/platform-Windows-0078D4" alt="Windows">
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-MIT-green.svg" alt="MIT license"></a>
</p>

<p align="center">
  <a href="https://addons.mozilla.org/en-US/firefox/addon/zen-explorer/">Install extension</a> ·
  <a href="https://github.com/ShivaanshKanchan2006/zen-explorer/releases/tag/v1.1.0">Download companion</a> ·
  <a href="#installation">Installation</a> ·
  <a href="#features">Features</a> ·
  <a href="#screenshots">Screenshots</a> ·
  <a href="#performance">Performance</a> ·
  <a href="#development">Development</a> ·
  <a href="https://github.com/ShivaanshKanchan2006/zen-explorer/issues">Issues</a>
</p>

Zen Explorer is a Windows file manager integrated into Zen Browser and compatible Firefox-based browsers through a WebExtension and a lightweight, separately installed Windows companion. Browse drives, organize files, preview documents, search folders, handle archives and verify file integrity without constantly switching to Windows Explorer.

**Local-first. No cloud account, telemetry, remote file-upload service or permanent background helper required.** Zen Explorer is an independent project, not affiliated with Zen Browser, Mozilla or Microsoft.

> [!NOTE]
> **Release status:** [Zen Explorer v1.1.0 is available on Mozilla Add-ons](https://addons.mozilla.org/en-US/firefox/addon/zen-explorer/). The separate [Windows companion v1.1.0](https://github.com/ShivaanshKanchan2006/zen-explorer/releases/tag/v1.1.0) is available as a public prerelease. Automated Windows, Firefox and Zen tests passed; the maintainer reports passing the final desktop checks. A fresh end-to-end test of the store-installed extension and companion remains unverified.

![Zen Explorer file browser and Details panel](docs/screenshots/ZenExplorer-preview.png)

<sub>Actual extension UI captured with simulated filesystem fixtures, from v1.0.1. The current source is v1.1.0.</sub>

## Features

| Area | Capabilities |
| --- | --- |
| **Navigation** | This PC, local drives, removable drives, standard user folders, expandable directory tree, pinned folders, optional recent folders, breadcrumbs, typed paths and navigation history. |
| **File operations** | Create, rename, batch rename, cut, copy, paste, direct transfers, recycle, eligible undo/redo and tab-local activity history. |
| **Search** | Current-folder filtering, recursive local search and optional Everything indexed search. |
| **Preview** | Images, text, code, JSON/CSV, bounded Office text extraction, ZIP listings and supported Windows shell thumbnails. Open PDFs and media in Zen or external applications. |
| **Archives** | ZIP creation/extraction, standard TAR and GZIP extraction, and optional 7-Zip support for additional formats. |
| **File integrity** | SHA-256 checksums, optional verified copying, file and folder comparison, duplicate discovery and hidden/read-only attributes. |
| **Windows integration** | System clipboard, folder picker, default file associations, Properties, shortcuts, PowerShell, experimental classic shell menu and Recycle Bin browsing/restoration. |
| **Customization** | Browser-theme matching, light/dark palettes, custom colors, density, folder colors, corners, thumbnails, icons, selection checkboxes, collapsible sidebar and adaptive layouts. |

### File management

- Use Details or Grid view, sort and filter files, and navigate paginated listings with multi-selection and wildcard filename selection.
- Use the real Windows file clipboard across Zen Explorer tabs and Windows Explorer, or transfer directly to a chosen folder without replacing clipboard contents.
- Monitor supported transfer progress, throughput and estimated remaining time. Cancel supported operations or stop a batch after its current item.
- Skip existing destinations or keep both copies; there is no automatic overwrite.
- Import individually dropped files from other applications (up to 20 files, 128 MiB each).
- Open folders in browser tabs, including multiple selected folders, and work alongside websites using Zen split view.
- Choose manual, live-notification or periodic folder refresh. Export/import settings and pinned folders; recent history is excluded from exported settings.

### Search

| Mode | Scope |
| --- | --- |
| This folder | Filter the current directory |
| This folder + subfolders | Recursively search local folders |
| Everything | Indexed filename/path search through optional Everything ES |

Sort and filter search results, copy paths and navigate to containing folders.

### Preview and file tools

Inspect metadata and folder sizes, find text within loaded previews, toggle wrapping, copy text and view structured JSON/CSV when supported. DOCX, PPTX and XLSX previews extract bounded readable text rather than reproducing full Office layouts. Windows visual thumbnails depend on available shell providers.

Compare files and directory trees by their main contents, scan for matching non-empty duplicates, and optionally verify staged copies with SHA-256 before publication. These tools do not compare every Windows security attribute, alternate data stream or filesystem metadata field.

### Archive support

| Format | Operations |
| --- | --- |
| ZIP | Create, extract, list |
| TAR (standard USTAR) | Extract |
| GZIP, TAR.GZ / TGZ | Decompress or extract |
| 7Z, RAR | Extract and list with optional 7-Zip |
| XZ, BZIP2 | Decompress with optional 7-Zip |

With 7-Zip installed, supported archives can also be tested or opened in the external archive manager. Staging and unsafe-path checks reduce extraction risks; format and size limits apply.

## Screenshots

These are captures of the implemented v1.0.1 UI using disposable simulated data, not generated concept images. Some details may differ in v1.1.0.

<table>
  <tr>
    <td width="50%"><a href="docs/screenshots/ZenExplorer-context-menu.png"><img src="docs/screenshots/ZenExplorer-context-menu.png" alt="Context menu and file actions"></a><br><strong>File actions and context menu</strong></td>
    <td width="50%"><a href="docs/screenshots/ZenExplorer-copy-polished.png"><img src="docs/screenshots/ZenExplorer-copy-polished.png" alt="Copy to folder dialog"></a><br><strong>Direct file transfers</strong></td>
  </tr>
  <tr>
    <td><a href="docs/screenshots/ZenExplorer-long-pins-split.png"><img src="docs/screenshots/ZenExplorer-long-pins-split.png" alt="Compact split-view layout with pinned folders"></a><br><strong>Adaptive layout and pinned folders</strong></td>
    <td><a href="docs/screenshots/ZenExplorer-settings.png"><img src="docs/screenshots/ZenExplorer-settings.png" alt="Theme and appearance settings"></a><br><strong>Appearance and settings</strong></td>
  </tr>
  <tr>
    <td><a href="docs/screenshots/ZenExplorer-recycle-polished.png"><img src="docs/screenshots/ZenExplorer-recycle-polished.png" alt="Recycle Bin with original file locations"></a><br><strong>Recycle Bin integration (experimental)</strong></td>
    <td><a href="docs/screenshots/ZenExplorer-preview.png"><img src="docs/screenshots/ZenExplorer-preview.png" alt="File details and preview"></a><br><strong>File details and preview</strong></td>
  </tr>
</table>

## Installation

Zen Explorer has **two required parts**: the browser extension and the local Windows companion. Installing the extension alone does not provide filesystem access.

### Requirements

- Windows; .NET Framework 4.8 is recommended.
- Zen Browser with Firefox's built-in data consent support, or Firefox 140 or later. Real native-messaging smoke tests passed in Zen 1.25b and standard Firefox. Private browsing windows are not supported.
- The companion implements protocol 1 / `core-v1`. Existing v1.0.1 companions need a one-time upgrade.
- Administrator access is not required for the normal per-user installation.
- A C# compiler is required for source installation; the precompiled companion installer does not require one.

### Install the Windows companion (available now)

1. Download [ZenExplorer-Companion-v1.1.0.exe](https://github.com/ShivaanshKanchan2006/zen-explorer/releases/download/v1.1.0/ZenExplorer-Companion-v1.1.0.exe) and its [SHA-256 checksum](https://github.com/ShivaanshKanchan2006/zen-explorer/releases/download/v1.1.0/COMPANION-SHA256SUMS.txt) from the [official GitHub prerelease](https://github.com/ShivaanshKanchan2006/zen-explorer/releases/tag/v1.1.0).
2. Compare the downloaded installer's SHA-256 with the checksum file using PowerShell: `Get-FileHash -Algorithm SHA256 .\ZenExplorer-Companion-v1.1.0.exe`.
3. Finish transfers and close Zen Explorer tabs, then run the verified installer if your Windows security policy permits it. It installs for the current user. The installer is **not Authenticode-signed**; do not bypass security warnings.

### Install the browser extension

1. Install [Zen Explorer from Mozilla Add-ons](https://addons.mozilla.org/en-US/firefox/addon/zen-explorer/) in a supported desktop browser on Windows.
2. Review and accept the required local-data permissions, then open Zen Explorer using its toolbar button or `Alt+Shift+E`.
3. With the matching Windows companion installed, use **Check connection** on the setup screen. Test with disposable files before working with important data.

The extension and companion are separate downloads; the extension alone cannot access local files. Do not disable browser signature checks.

### Test the current source (contributors)

1. [Download the v1.1.0 submission source ZIP](https://github.com/ShivaanshKanchan2006/zen-explorer/archive/207ccede24a5929db21d9774ff8904ab23723445.zip) and extract it, or clone the repository and check out that commit.
2. Finish active transfers, close existing Zen Explorer tabs and export preferences if upgrading.
3. Review `Install.ps1` and run `Install.cmd` from the extracted folder. This builds and registers the companion for the current user.
4. Open `about:debugging#/runtime/this-firefox` in Zen or compatible Firefox and choose **Load Temporary Add-on**.
5. Select `extension/manifest.json` and accept required data permissions if prompted.
6. Click the Zen Explorer toolbar icon or press `Alt+Shift+E`.

Temporary add-ons need to be loaded again after a browser restart. Test with disposable files before working with important data. [CI run #20](https://github.com/ShivaanshKanchan2006/zen-explorer/actions/runs/46310544394) contains the build used for the public companion prerelease; its temporary artifacts may expire. Use [GitHub Releases](https://github.com/ShivaanshKanchan2006/zen-explorer/releases/tag/v1.1.0) for the persistent download. The companion installer is not Authenticode-signed.

### Optional integrations

- **Everything:** install [Everything and its official ES command-line utility](https://www.voidtools.com/downloads/). Put `es.exe` in `%LOCALAPPDATA%\ZenExplorer` for indexed search.
- **7-Zip:** install [7-Zip](https://www.7-zip.org/) in its normal Program Files location for additional archive operations.

Neither integration is bundled or required for ordinary file browsing.

### Update or remove

Close Explorer tabs and finish transfers before changing the companion. Export settings first. For source installations, use `Uninstall.cmd` to remove the helper and native registration; for packaged installations, use Windows Installed Apps. Remove the extension separately through the browser. Optional Everything ES is retained. No background update service is installed.

See the [installation and removal guide](docs/INSTALLATION.md), [companion compatibility contract](docs/PROTOCOL.md) and [signing guide](docs/SIGNING.md).

## Keyboard shortcuts

| Shortcut | Action |
| --- | --- |
| `Alt+Shift+E` | Open Zen Explorer |
| `Alt+Left` / `Alt+Right` / `Alt+Up` | Back / forward / parent |
| `Ctrl+L` / `Ctrl+F` | Focus folder address / search |
| `Ctrl+B` | Toggle navigation sidebar |
| `F5` | Refresh |
| `Ctrl+Shift+N` | Create folder |
| `Ctrl+X` / `Ctrl+C` / `Ctrl+V` | Cut / copy / paste |
| `Ctrl+Shift+C` | Copy selected paths as text |
| `Ctrl+A` | Select current page |
| `F2` | Rename or batch rename |
| `Delete` | Recycle selected items |
| `Ctrl+Z` / `Ctrl+Y` | Undo / redo eligible operations |
| `Enter` / `Space` | Open selected item / details and preview |
| `Alt+Enter` | Native Windows Properties (one selection) |
| `Shift+F10` | Native classic context menu (one selection; experimental) |

Shortcuts apply in the Explorer tab, except the extension launch shortcut. Browser/system shortcut conflicts may take precedence.

## Performance

The companion starts on demand rather than running as a permanent service. Bounded read-only sessions reuse it for navigation; write operations use isolated connections. Paging, lazy tree expansion and bounded previews limit unnecessary work.

The following are **v1.0.1 native-helper benchmarks from one Windows machine**, not browser-wide resource measurements or v1.1.0 comparative results.

| Workload | Cold request | Warm request |
| --- | ---: | ---: |
| List 25 files | 107.71 ms | 4.43 ms |
| List 1,200 files | 116.29 ms | 8.36 ms |

| Other measurements | v1.0.1 |
| --- | ---: |
| Peak helper working set | 35.61 MiB |
| Ordinary copy, mean throughput | 270.44 MiB/s |
| SHA-256 verified copy, mean throughput | 175.84 MiB/s |
| Automated native checks | 9/9 passed |

Listing timings exclude browser rendering. Transfer tests used small, same-volume 32 MiB files and are cache-sensitive. Memory excludes browser processes. v1.1.0 also ran native benchmarks in Windows CI; no controlled same-machine performance improvement is claimed.

[Benchmark data and methodology](docs/benchmarks/README.md) · [Testing and validation](docs/TESTING.md)

## Architecture

```mermaid
flowchart LR
    A["Zen / Firefox extension"] <-->|"Local native messaging"| B["On-demand C# companion"]
    B --> C["Windows filesystem and shell"]
    B -. optional .-> D["Everything ES"]
    B -. optional .-> E["7-Zip"]
```

The frontend uses vanilla JavaScript, HTML and CSS without a bundler. The companion uses C# and Windows APIs under the current user's privileges. There is no local HTTP server, remote service or mandatory external indexer.

## Privacy and safety

The extension exchanges local paths, search queries, clipboard information, metadata and user-selected file contents with the companion on the same machine. Preferences and pins are stored locally by the browser. There is no runtime telemetry or remote file-upload service implemented by Zen Explorer.

The required `nativeMessaging` and `storage` permissions support local file operations and preferences. Firefox's built-in data consent declarations conservatively cover categories that arbitrary selected files may contain, not specialized collection of sensitive data. The extension fails closed if the required grants are unavailable. No website host permissions or browser history/bookmark access are requested. Optional external programs and the Windows shell have their own behavior and policies.

Keep backups. Collision protection, staged transfers, archive path checks and operation-specific undo reduce risk but are not a substitute for backups or an independent security audit.

### Known limitations

- Regular items on supported absolute Windows drive paths; UNC/network paths and virtual shell items are unsupported.
- No native outbound drag-and-drop or folder drag-in; use the Windows clipboard.
- Active cancellation of cross-drive folder moves and cross-drive move undo are unsupported.
- Undo/redo is operation-specific, not a general-purpose recovery system.
- Classic shell menus, shell thumbnails and eligible Recycle Bin restoration depend on Windows and are not guaranteed for every file or locale.
- Preview, search, comparison and archive operations have bounds. Office previews do not reproduce original layouts.
- Browser support depends on Firefox data consent and native-messaging compatibility. The native companion is Windows-only.

[Privacy disclosure](PRIVACY.md) · [Security policy](SECURITY.md)

## Development

```bash
git clone https://github.com/ShivaanshKanchan2006/zen-explorer.git
cd zen-explorer
```

| Directory | Purpose |
| --- | --- |
| `extension/` | WebExtension UI, scripts, styles, icon and manifest |
| `native/` | C# Windows companion |
| `installer/` | Companion build, per-user setup and deterministic package creation |
| `tests/` | Native, browser, UI, packaging and benchmark tests |
| `docs/` | Installation, architecture, screenshots and validation evidence |

For source building and testing, see the [development guide](docs/DEVELOPMENT.md). Native Windows tests use disposable fixtures. The CI-only extra acceptance script must not be run on a personal machine because it replaces the system clipboard.

### Validation

| Coverage | Verified evidence |
| --- | --- |
| UI, layout, dialogs, setup, manifest and package integrity | Passed in CI |
| Windows compile, installer, repair, upgrade from v1.0.1 and removal | Passed in CI |
| Nine automated native stages, archive safety and optional 7-Zip tests | Passed in CI |
| Real Windows clipboard, stale token and distinct-volume move tests | Passed in CI |
| Actual Firefox and Zen 1.25b temporary extension/native integration | Passed in CI |
| Seven final interactive desktop checks | Passed, maintainer-reported |
| Mozilla Add-ons listing | [v1.1.0 publicly available](https://addons.mozilla.org/en-US/firefox/addon/zen-explorer/) |
| End-to-end store installation and restart persistence | Not yet verified |

[Expanded CI run #16](https://github.com/ShivaanshKanchan2006/zen-explorer/actions/runs/46306509204) · [Latest verified acceptance run #19](https://github.com/ShivaanshKanchan2006/zen-explorer/actions/runs/46307279473) · [Release readiness](docs/RELEASE-READINESS.md) · [Changelog](CHANGELOG.md)

CI results describe tested scenarios, not a guarantee of correctness on all systems or an independent audit.

## Support and contributing

- [Report a reproducible bug or request a feature](https://github.com/ShivaanshKanchan2006/zen-explorer/issues). Include versions and steps using synthetic files; do not upload private files, local paths, raw logs or clipboard contents.
- For security issues, follow the [security policy](SECURITY.md) instead of posting exploit details publicly.
- Read [CONTRIBUTING.md](CONTRIBUTING.md) before proposing code changes.

## License

[MIT](LICENSE) is the maintainer-selected license for original Zen Explorer contributions to the extent contributors have the right to license them. Third-party programs, installation components, trademarks and assets retain their own terms. See [third-party notices](THIRD_PARTY_NOTICES.md). Final provenance and binary distribution review remain separate from source availability.

Zen Explorer is unofficial and is not endorsed by Zen Browser, Mozilla or Microsoft.
