# Installation, updates and removal

## Public source candidate — v1.1.0

Use Firefox 140+ or a Zen build that supports Firefox's built-in data consent. Accept the required permissions at installation/update. If data grants are unavailable, the extension will not contact the companion. Follow the README temporary-loading procedure. For v1.0.1 install the matching companion. v1.1.0 introduces a protocol compatibility contract; see PROTOCOL.md. It compiles locally using the Windows .NET Framework compiler, installs into `%LOCALAPPDATA%\ZenExplorer` and registers the current user's Mozilla native messaging host. It creates no service or scheduled task. Review `Install.ps1` before running it. The process-local PowerShell execution policy option in the CMD wrapper does not alter the machine policy.

Optional Everything: install from https://www.voidtools.com/ and obtain its official ES command-line utility; place `es.exe` in the companion directory. Optional 7-Zip: install from https://www.7-zip.org/ in its default location. Neither is bundled.

## Updates

Export settings, finish transfers and close Explorer tabs. Remove the temporary add-on, install the matching companion, and load the matching manifest. Run `ReleaseCheck.cmd` after updates. Keep a known-good version for rollback. Reinstalling an earlier version does not undo user file changes.

**v1.1.0 candidate:** use the precompiled per-user setup once built and verified. It invokes the transactional Install.ps1 registration path with a build-time SHA-256 and checks the executable version. Close Explorer tabs before setup/repair. Existing v1.0.1 helpers need a one-time upgrade; future compatible protocol-1 builds can interoperate. Do not bypass protocol checks. Installation, repair, v1.0.1 upgrade and uninstall passed Windows CI; the maintainer reports passing the seven final interactive desktop checks. Permanent signed installation remains pending. No automatic update service is installed.

## Removal

Finish transfers, remove the extension and run `Uninstall.cmd`. Review the uninstaller; it removes the local helper and host registration, retaining optional Everything ES. Browser-local settings are managed by the browser. Independently installed software is unaffected.

The setup wizard is currently unsigned and not a release-approved binary. The matching candidate source is available at [commit 207cced](https://github.com/ShivaanshKanchan2006/zen-explorer/tree/207ccede24a5929db21d9774ff8904ab23723445); [CI run #19](https://github.com/ShivaanshKanchan2006/zen-explorer/actions/runs/46307279473) contains a temporary candidate artifact. Use source installation for local acceptance with disposable files; no permanent binary download is published yet. Permanent extension installation requires Mozilla signing. See [extension signing guide](SIGNING.md).
