# v1.1.0 public-release candidate checklist

## Established evidence
- v1.0.1 passed all nine native Windows stages in the supplied local report; six sanitized numeric CSVs are in `benchmarks/v1.0.1/`. Raw logs/environment information are excluded.
- v1.1.0 CI run #8 passed the mocked UI and Windows native/installer/package checks at commit `e1f063a`. A subsequent revision adds real Firefox integration coverage and disables private-window use. Final acceptance still requires a green run for the exact candidate, manual Zen checks and signed installation.

## Before any public release
- GitHub Actions: green source, simulated UI, Windows compile, precompiled setup/repair/uninstall, native tests, real Firefox smoke and package verification. Inspect output and download the exact candidate assets. Installer is not Authenticode-signed; disclose SmartScreen risk, never ask users to bypass security warnings. Obtain a signing identity if needed.
- Real Windows: install cleanly in a separate test account or VM, upgrade from v1.0.1, verify setup retry, rollback, uninstallation and optional integrations; repeat ReleaseCheck. Test standard Firefox and Zen, actual shell menu, clipboard, cross-drive moves, Recycle Bin, theme and split view with disposable fixtures.
- Review native path/reparse safety, races, archive handling, helper registration, installer update and uninstall behavior. Existing safeguards are not a full independent security audit.
- MIT selected and approved by the maintainer, conditional on final ownership and third-party review. License and third-party notices are staged in this private candidate. Confirm provenance and any rights to contributions/assets, exact Inno Setup build version/terms, and review Git history, release artifacts and commit email metadata before changing visibility.
- Manifest declaration implemented using the built-in Firefox 140+ consent system, with fail-closed behavior when grants are unavailable. The conservative mapping for opaque local file contents is documented in SIGNING.md and PRIVACY.md; submit it for Mozilla review rather than seeking mandatory pre-approval. Test actual installation/update consent prompts and Zen support. Ensure companion download availability for reviewers and public users before listing publication.
- Obtain Mozilla developer account approval and a signed XPI. Test persistent signed installation, restart and future compatible companion updates. No public store submission or visibility change until owner approves.

## Candidate listing copy
**Zen Explorer — local Windows file manager for Zen and Firefox** (unofficial)

Browse drives, pin folders, copy and move files using the Windows clipboard, search local folders, inspect files, manage ZIP archives, calculate SHA-256 checksums and find duplicate files inside your browser workspace. Requires a separately installed Windows companion. Optional Everything and 7-Zip integrations extend search and archive support. The extension exchanges local file paths, selected content, metadata and clipboard data with the companion; no telemetry or remote file upload service is implemented. Shell features have Windows-dependent limitations. Not affiliated with Zen Browser or Mozilla.

Use synthetic screenshots only; existing screenshots depict the v1.0.1 UI. Refresh the main workspace, context menu, preview, split view and setup screenshots for the final version. Review store asset dimensions and listing requirements at submission.
