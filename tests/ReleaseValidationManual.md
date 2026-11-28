# v1.0.1 Windows release validation

## 1. Automated acceptance (required)

Export settings using the previous build. Keep the validated v0.18.0 available for rollback. Close Zen Explorer tabs, finish all transfers, remove the temporary extension and run v1.0.1 `Install.cmd`. If installation fails, do not load the new add-on; capture the error. The installer attempts to restore old helper/manifest and registration on caught failures; if rollback fails, it reports backup paths. Do not deliberately interrupt an install or edit registry keys on your daily machine. Test fault injection only in an isolated Windows VM.

Double-click `ReleaseCheck.cmd` from the extracted folder. This is a local, opt-in check. It requires the installed matching helper and Windows PowerShell 5.1. Test writes are confined to fresh temp fixtures; optional 7-Zip tests may skip when not installed. It creates a new `ReleaseCheck-*` folder in the package directory with `summary.csv`, individual logs, benchmark raw CSVs and minimal environment details. Review logs for private paths or filenames before sharing. A failed protocol test blocks later checks; a failed filesystem test does not block the independent import and benchmark fixtures; optional skips and late cancellation races are reported in logs and must be reviewed, even when the overall result is PASS. The timeouts are for disposable tests, not normal file operations. No changes to clipboard, browser settings or real user files are intended.

## 2. Manual actual Zen checks (required)

Load `extension/manifest.json` temporarily. Follow `FinalReleaseManual.md` and `ReleaseCandidateManual.md` for existing UI workflows plus ClipboardManual.md, CrossDriveManual.md, FeatureCompletionManual.md and RestoreManual.md. Validate Properties and full Windows context menu; PDF/media opening; Zen theme/Sine/Mods and split view; keyboard navigation and screen-reader behavior; clipboard interoperability; ordinary/verified copies and cancellation; cross-drive file and folder moves using disposable files. If a transfer reports an error, inspect both source and destination before retrying. Validate optional 7-Zip only when installed. Do not test risky rollback or Recycle Bin restoration on important data.

## 3. Performance (required)

Use `FinalPerformanceManual.md` for the new read-session and transfer measurements and actual Zen process sampling.

The automated benchmark reports helper round-trip and native listing latency for 25 and 1200 synthetic files (7 repetitions by default). This is not a measurement of browser memory or sustained disk transfer speed. Record Task Manager and Zen about:processes with comparable conditions: (a) Zen without extension tabs; (b) one explorer tab on manual refresh, no thumbnails; (c) ordinary directory browsing, preview and split view; (d) optional native icons/thumbnails/live refresh. Record median and p95 from logs; repeat v0.17.1 with equivalent folder size and settings if comparison is needed. Use the in-app diagnostics and native `tests/Benchmark.ps1` for a specific directory. Do not assume a speedup.

## 4. Release decision

Block v1.0 for native compilation failures, unexpected output publication or data loss, clipboard corruption, broken core Zen flows or significant performance regressions. Review unresolved audit limitations (Windows shell/provider behavior, filesystem race conditions, cross-drive folder cancellation, optional archives, read-only preview limitations). Permanent install requires a signed XPI; follow docs/SIGNING.md only after release acceptance. Do not disable signature enforcement. Native tests have not been executed by the developer in the Linux environment.
