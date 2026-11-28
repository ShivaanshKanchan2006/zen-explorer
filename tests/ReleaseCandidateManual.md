# v0.16.0 release-candidate acceptance checklist (Windows + actual Zen)

Use disposable files only. Finish active transfers, back up preferences through Settings, retain the prior package and update the helper and add-on together using README.md. This checklist is supplied, not executed in the Linux development environment. Record Windows version, Zen version, theme/Mods, disk types, pass/fail and exact errors. Do not sign until blocking failures have been corrected.

| Test | Expected result |
|---|---|
| Installer | Compiles helper, checks v0.16.0, registers current-user native host; no service or profile modification. |
| Smoke test | `powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\tests\WindowsSmoke.ps1` succeeds. |
| Ordinary direct copy | Select a small file, Transfer to > Copy to folder; unchecked Verify file integrity; correct destination, no unwanted confirmation if setting off. |
| Verified direct copy | Select checkbox, copy a disposable file and folder to another folder; verify expected hashes independently with `Get-FileHash -Algorithm SHA256`. |
| Cancel/reset | Check Verify, cancel; reopen Copy and ensure unchecked. Move, rename, New and other dialogs must not show it. |
| Copy confirmation | Enable Confirm before copying; confirm dialog still offered for ordinary and verified copies, cancel must not write files. |
| Conflicts | With Skip existing, original destination unchanged; with Keep both, unique copy created. Cancel active copy and verify staging cleanup. |
| Clipboard | Set Windows clipboard before direct copy; ensure contents unchanged; also test regular Ctrl+C/X/V across Zen and Windows. |
| Details | Select txt, empty txt, JSON, CSV, image, PDF, archive, folder and linked path (if available). Confirm context-relevant controls only. |
| File tools | In Details and item/More menus, request checksum; cancel and rerun; compare known checksum; return to normal preview. Select two ordinary files/folders and compare; scan a disposable folder for duplicates. |
| Structured previews | Switch JSON/CSV between raw and formatted; raw search/wrap unavailable while formatted, Copy raw text still works; return to raw. Truncated JSON should not offer formatting. |
| History | Create, rename, Undo/Redo; Activity in same toolbar group. Operation history remains tab-local; no duplicate item count in idle footer. |
| Theme and split view | Match Zen's exposed theme, try light/dark and existing custom overrides; check keyboard access, narrow toolbar, menus, modal layout, text contrast. |
| Real Windows acceptance | Run ClipboardManual.md, CrossDriveManual.md, FeatureCompletionManual.md, RestoreManual.md, PropertiesManual.ps1 and ContextMenuManual.ps1 as applicable. Validate ZIP/7z, PDF, native properties, Recycle Bin and transfers using disposable data. |
| Performance | Use Settings > Performance > Performance diagnostics and `tests\Benchmark.ps1`; record helper latency, listing time, RAM/CPU in Task Manager while idle, opening a large folder, scrolling and previewing. Compare equivalent v0.15.0 and v0.16.0 workloads; no numerical improvement presumed. |
| Security/release | Review the documented limitations in SECURITY.md; review race/reparse paths, archive edge cases, clipboard changes and cancellation. Do not disable browser signing checks. |

Rollback: close explorer tabs and remove temporary v0.16.0 add-on, reinstall the matching v0.15.0 helper, reload its manifest, restore preferences if necessary. Check both source and destination before retrying any interrupted write. No rollback is intended to undo user data changes.
