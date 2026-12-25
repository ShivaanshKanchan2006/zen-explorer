# Security policy

Zen Explorer operates with the current Windows user's filesystem privileges. Never run the companion with elevated privileges. The source repository is public and [Zen Explorer v1.1.0 is available on Mozilla Add-ons](https://addons.mozilla.org/en-US/firefox/addon/zen-explorer/). The Windows companion is publicly available as a v1.1.0 prerelease; a fresh end-to-end store-installation test remains unverified. The companion installer is not Authenticode-signed. No formal support commitment has been made.

## Report a vulnerability

Do not post exploits, real paths, files, credentials or clipboard data in public issues. Contact the repository owner privately. GitHub private vulnerability reporting should be enabled and the contact route confirmed. Include the version, reproducible steps using synthetic data, expected and actual behavior, and impact. Do not test against other users' files or accounts.

## Scope and limitations

Staged transfers, no automatic overwrite, bounded native sessions, path validation and operation-specific identity checks reduce risk but do not guarantee safety against every filesystem race, malformed archive or third-party shell extension. Keep backups. The v1.1.0 automated Windows, UI, Firefox and Zen tests are evidence of tested scenarios only; see [release readiness](docs/RELEASE-READINESS.md) for remaining publication gates.
