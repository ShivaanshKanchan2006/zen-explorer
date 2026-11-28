# Installation, updates and removal

## Current private preview

Follow the README temporary-loading procedure. Install only the matching version of the Windows companion. It compiles locally using the Windows .NET Framework compiler, installs into `%LOCALAPPDATA%\ZenExplorer` and registers the current user's Mozilla native messaging host. It creates no service or scheduled task. Review `Install.ps1` before running it. The process-local PowerShell execution policy option in the CMD wrapper does not alter the machine policy.

Optional Everything: install from https://www.voidtools.com/ and obtain its official ES command-line utility; place `es.exe` in the companion directory. Optional 7-Zip: install from https://www.7-zip.org/ in its default location. Neither is bundled.

## Updates

Export settings, finish transfers and close Explorer tabs. Remove the temporary add-on, install the matching companion, and load the matching manifest. Run `ReleaseCheck.cmd` after updates. Keep a known-good version for rollback. Reinstalling an earlier version does not undo user file changes.

**Public release gate:** current helper/extension versions must match. Mozilla-managed extension auto-updates can temporarily disconnect a mismatched helper. A tested protocol compatibility contract and guided upgrade workflow must be completed before public listing. Do not bypass version checks.

## Removal

Finish transfers, remove the extension and run `Uninstall.cmd`. Review the uninstaller; it removes the local helper and host registration, retaining optional Everything ES. Browser-local settings are managed by the browser. Independently installed software is unaffected.

Permanent installation requires Mozilla signing. See [extension signing guide](SIGNING.md).
