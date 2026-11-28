# Security policy

Zen Explorer operates with the current Windows user's filesystem privileges. Never run the companion with elevated privileges. The project is currently an unsigned private preview. The v1.0.1 line is the active candidate; no public support commitment has been made.

## Report a vulnerability

Do not post exploits, real paths, files, credentials or clipboard data in public issues. Contact the repository owner privately; before public launch enable GitHub private vulnerability reporting and confirm a contact route. Include the version, reproducible steps using synthetic data, expected and actual behavior, and impact. Do not test against other users' files or accounts.

## Scope and limitations

Staged transfers, no automatic overwrite, bounded native sessions, path validation and operation-specific identity checks reduce risk but do not guarantee safety against every filesystem race, malformed archive or third-party shell extension. Keep backups. The v1.0.0 automated Windows report and simulated UI results are evidence of tested scenarios only; see `docs/DEVELOPMENT.md` for remaining public-release gates.
