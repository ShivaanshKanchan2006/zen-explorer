# v1.1.0 public-release candidate checklist

## Established evidence
- v1.0.1 passed all nine native Windows stages in the supplied local report; six sanitized numeric CSVs are in `benchmarks/v1.0.1/`. Raw logs/environment information are excluded.
- v1.1.0 changes protocol, installer and onboarding; it needs its own acceptance. Simulated UI tests do not establish actual Firefox/Zen or Windows behavior.

## Before any public release
- GitHub Actions: green source, simulated UI, Windows compile, precompiled setup/repair/uninstall, native tests and package verification. Inspect output and download the exact candidate assets. Installer is not Authenticode-signed; disclose SmartScreen risk, never ask users to bypass security warnings. Obtain a signing identity if needed.
- Real Windows: install cleanly in a separate test account or VM, upgrade from v1.0.1, verify setup retry, rollback, uninstallation and optional integrations; repeat ReleaseCheck. Test standard Firefox and Zen, actual shell menu, clipboard, cross-drive moves, Recycle Bin, theme and split view with disposable fixtures.
- Review native path/reparse safety, races, archive handling, helper registration, installer update and uninstall behavior. Existing safeguards are not a full independent security audit.
- Confirm original ownership and third-party asset/dependency notices; owner approval of a redistribution license is mandatory. MIT is proposed, not yet granted. Review Git history, release artifacts and commit email metadata before changing visibility.
- Confirm Mozilla classification and consent for arbitrary user-selected local files, clipboard contents and local path/search data sent via native messaging. The taxonomy has no single generic local-file type; do not assert `none` or invent a permission. Use the latest official policies, implement any required consent, set the manifest declaration only after classification and test install/update prompts on supported browser versions. See SIGNING.md.
- Obtain Mozilla developer account approval and a signed XPI. Test persistent signed installation, restart and future compatible companion updates. No public store submission or visibility change until owner approves.

## Candidate listing copy
**Zen Explorer — local Windows file manager for Zen and Firefox** (unofficial)

Browse drives, pin folders, copy and move files using the Windows clipboard, search local folders, inspect files, manage ZIP archives, calculate SHA-256 checksums and find duplicate files inside your browser workspace. Requires a separately installed Windows companion. Optional Everything and 7-Zip integrations extend search and archive support. The extension exchanges local file paths, selected content, metadata and clipboard data with the companion; no telemetry or remote file upload service is implemented. Shell features have Windows-dependent limitations. Not affiliated with Zen Browser or Mozilla.

Use synthetic screenshots only; existing screenshots depict the v1.0.1 UI. Refresh the main workspace, context menu, preview, split view and setup screenshots for the final version. Review store asset dimensions and listing requirements at submission.
