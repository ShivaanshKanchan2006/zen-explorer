# v1.0.1 final acceptance

Keep a known-good rollback package. Export settings and finish any transfers. Install the matching v1.0.1 helper, run ReleaseCheck.cmd, then load the temporary extension. All tests must pass before using important data. The development environment ran simulated Chromium tests, not these native or real Zen checks.

- Pin a disposable folder with a long name and deep path. Open This PC, check the pin tiles and sidebar; hover for the full path. Right-click and Copy path as text; confirm it is complete. Unpin from This PC and confirm its tile disappears immediately.
- Enable recent folders and navigate to long paths. Back/forward/history, breadcrumbs and typed address must use the complete path. Verify the current breadcrumb is visible; earlier breadcrumbs remain horizontally scrollable.
- Test a regular window and Zen split view with the navigation sidebar open and closed, at different zoom levels. Select a long filename in Details and Grid views, open Details, right-click and use a nested menu, and open Copy to folder and Settings. The content must not be pushed off-screen, controls must remain reachable and lengthy paths must not overlap adjacent text. Test your existing theme and custom palette.
- Follow ClipboardManual.md, CrossDriveManual.md, FeatureCompletionManual.md, RestoreManual.md, and the native Properties and context-menu checks. Test on disposable files. Some Windows-only features remain experimental.
- Follow FinalPerformanceManual.md to measure actual Zen memory and CPU if desired. v0.18.0's nine passing automated tests and benchmarks establish the native baseline, not a direct test of v1.0.1.
- After acceptance and completion of signing review, follow docs/SIGNING.md. Do not disable signature checks.

If any core operation fails, stop and inspect source/destination before retrying. To roll back, close tabs, remove the temporary add-on, run the previous v0.18.0 Install.cmd and load its manifest; restore settings if needed. Rollback is not an undo of user file changes.
