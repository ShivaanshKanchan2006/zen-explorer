# v1.1.0 public-release candidate checklist

## Established evidence
- v1.0.1 passed all nine native Windows stages in the supplied local report; six sanitized numeric CSVs are in `benchmarks/v1.0.1/`. Raw logs/environment information are excluded.
- v1.1.0 [CI run #12](https://github.com/ShivaanshKanchan2006/zen-explorer/actions/runs/46298121356) passed UI, Windows compile, install/repair, native tests, real Firefox integration, uninstall and packaging at `207ccede24a5929db21d9774ff8904ab23723445`. This is the submitted candidate source; later documentation/CI-only changes do not modify the extension payload.
- Repository visibility is public. Maintainer reports submitting the extension to AMO; review outcome and signed installation remain unverified.
- History screening covered 13 commits, commit email metadata, historical path lists, available text patches, the two large initially added source files and six synthetic UI screenshots. No obvious credentials or personal file paths were found. This was a limited pattern-based screen, not an independent security or provenance audit.
- Windows CI logs identify the installer compiler as Inno Setup 6.7.1. The upstream [license](https://github.com/jrsoftware/issrc/blob/main/license.txt) permits redistribution subject to its terms; [commercial licensing guidance](https://jrsoftware.org/inno-setup/purchase) requests commercial users purchase a license. Preserve upstream notices and verify exact build terms and maintainer provenance before binary release.

## Before any public release
- GitHub Actions: green source, simulated UI, Windows compile, precompiled setup/repair/uninstall, native tests, real Firefox smoke and package verification. Inspect output and download the exact candidate assets. Installer is not Authenticode-signed; disclose SmartScreen risk, never ask users to bypass security warnings. Obtain a signing identity if needed.
- Real Windows: install cleanly in a separate test account or VM, upgrade from v1.0.1, verify setup retry, rollback, uninstallation and optional integrations; repeat ReleaseCheck. Test standard Firefox and Zen, actual shell menu, clipboard, cross-drive moves, Recycle Bin, theme and split view with disposable fixtures.
- Review native path/reparse safety, races, archive handling, helper registration, installer update and uninstall behavior. Existing safeguards are not a full independent security audit.
- MIT selected and approved by the maintainer, conditional on final ownership and third-party review. License and third-party notices are staged in this private candidate. Confirm provenance and any rights to contributions/assets, exact Inno Setup build version/terms, and review Git history, release artifacts and commit email metadata before changing visibility.
- Manifest declaration implemented using the built-in Firefox 140+ consent system, with fail-closed behavior when grants are unavailable. The conservative mapping for opaque local file contents is documented in SIGNING.md and PRIVACY.md; submit it for Mozilla review rather than seeking mandatory pre-approval. Test actual installation/update consent prompts and Zen support. Ensure companion download availability for reviewers and public users before listing publication.
- Obtain Mozilla developer account approval and a signed XPI. Test persistent signed installation, restart and future compatible companion updates. The owner has authorized public source visibility and reports AMO submission. Do not claim approval or publish a production binary until the remaining acceptance and licensing gates are complete.

## Candidate listing copy
**Zen Explorer — local Windows file manager for Zen and Firefox** (unofficial)

Browse drives, pin folders, copy and move files using the Windows clipboard, search local folders, inspect files, manage ZIP archives, calculate SHA-256 checksums and find duplicate files inside your browser workspace. Requires a separately installed Windows companion. Optional Everything and 7-Zip integrations extend search and archive support. The extension exchanges local file paths, selected content, metadata and clipboard data with the companion; no telemetry or remote file upload service is implemented. Shell features have Windows-dependent limitations. Not affiliated with Zen Browser or Mozilla.

Use synthetic screenshots only; existing screenshots depict the v1.0.1 UI. Refresh the main workspace, context menu, preview, split view and setup screenshots for the final version. Review store asset dimensions and listing requirements at submission.
