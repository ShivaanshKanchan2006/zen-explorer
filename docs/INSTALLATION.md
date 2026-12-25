# Installation, updates and removal

## Windows companion — v1.1.0 public prerelease

Download the [Windows installer](https://github.com/ShivaanshKanchan2006/zen-explorer/releases/download/v1.1.0/ZenExplorer-Companion-v1.1.0.exe) and [SHA-256 checksum](https://github.com/ShivaanshKanchan2006/zen-explorer/releases/download/v1.1.0/COMPANION-SHA256SUMS.txt) from the [official release](https://github.com/ShivaanshKanchan2006/zen-explorer/releases/tag/v1.1.0). Compare the downloaded file's SHA-256 with the checksum using PowerShell (`Get-FileHash -Algorithm SHA256 .\ZenExplorer-Companion-v1.1.0.exe`). The installer is not Authenticode-signed; do not bypass Windows security warnings.

## Browser extension — v1.1.0

Install [Zen Explorer from Mozilla Add-ons](https://addons.mozilla.org/en-US/firefox/addon/zen-explorer/) in Firefox 140+ or a compatible Zen build on Windows. The browser extension requires the separately installed companion above. Review and accept the required local-data permissions, open Zen Explorer with its toolbar button or `Alt+Shift+E`, and use **Check connection** if needed. Test with disposable files before working with important data. A fresh end-to-end check of the store install and restart persistence remains unverified; do not disable signature checks.

## Source installation and temporary extension (contributors)

Use Firefox 140+ or a Zen build that supports Firefox's built-in data consent. Accept the required permissions at installation/update. If data grants are unavailable, the extension will not contact the companion. Follow the README temporary-loading procedure. For v1.0.1 install the matching companion. v1.1.0 introduces a protocol compatibility contract; see PROTOCOL.md. It compiles locally using the Windows .NET Framework compiler, installs into `%LOCALAPPDATA%\ZenExplorer` and registers the current user's Mozilla native messaging host. It creates no service or scheduled task. Review `Install.ps1` before running it. The process-local PowerShell execution policy option in the CMD wrapper does not alter the machine policy.

Optional Everything: install from https://www.voidtools.com/ and obtain its official ES command-line utility; place `es.exe` in the companion directory. Optional 7-Zip: install from https://www.7-zip.org/ in its default location. Neither is bundled.

## Updates

Export settings, finish transfers and close Explorer tabs. For a store-installed extension, use your browser's add-on update controls and install the compatible Windows companion when needed. For source-testing installs, remove the temporary add-on, install the matching companion, and load the matching manifest. Run `ReleaseCheck.cmd` from the source checkout after source updates. Keep a known-good version for rollback. Reinstalling an earlier version does not undo user file changes.

**v1.1.0 companion:** the [verified precompiled per-user setup](https://github.com/ShivaanshKanchan2006/zen-explorer/releases/tag/v1.1.0) is published. It invokes the transactional Install.ps1 registration path with a build-time SHA-256 and checks the executable version. Close Explorer tabs before setup/repair. Existing v1.0.1 helpers need a one-time upgrade; future compatible protocol-1 builds can interoperate. Do not bypass protocol checks. Installation, repair, v1.0.1 upgrade and uninstall passed Windows CI; the maintainer reports passing the seven final interactive desktop checks. The Mozilla Add-ons listing is live; a fresh persistent-installation smoke test remains unverified. The companion installs no automatic update service.

## Removal

Finish transfers and remove the extension. For the packaged companion, use Windows Installed Apps; for a source installation, run `Uninstall.cmd`. Review the uninstaller; it removes the local helper and host registration, retaining optional Everything ES. Browser-local settings are managed by the browser. Independently installed software is unaffected.

The published companion is an unsigned prerelease, built and tested by [CI run #20](https://github.com/ShivaanshKanchan2006/zen-explorer/actions/runs/46310544394) and hash-verified during [publication](https://github.com/ShivaanshKanchan2006/zen-explorer/actions/runs/46312224146). The exact submitted extension source is available at [commit 207cced](https://github.com/ShivaanshKanchan2006/zen-explorer/tree/207ccede24a5929db21d9774ff8904ab23723445). For regular installation use the [Mozilla Add-ons listing](https://addons.mozilla.org/en-US/firefox/addon/zen-explorer/); unsigned source builds are for temporary testing. See [extension signing guide](SIGNING.md).
