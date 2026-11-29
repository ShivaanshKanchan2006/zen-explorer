# Development

No frontend compilation is required. The extension-only XPI is a ZIP of files directly inside `extension/`, with the manifest at its root. An unsigned archive is not a signed add-on.

- Use Node.js for JavaScript syntax checks (`node --check extension/explorer.js`).
- Use Python 3 to run `python tests/repository_check.py` for static source checks.
- UI harness: Linux, Python Playwright and system Chromium at `/usr/bin/chromium` or Playwright-managed Chromium. Run `python tests/ui_smoke.py`, `python tests/layout_smoke.py`, `python tests/dialog_layout_smoke.py`. These use mocks, not the real Windows filesystem.
- Native acceptance: on Windows, install the matching helper with `Install.cmd`, then `ReleaseCheck.cmd`. The generated report contains local environment information; review before sharing. Test only on disposable data.
- `tests/PackageCheck.py` checks the complete release ZIP and its embedded XPI source parity. It takes the ZIP path as argument.

v1.1.0 CI is configured for static source checks, mocked Chromium UI, Windows native compilation/installer/repair/uninstall and disposable native checks. CI must succeed before candidate release; it cannot establish actual Zen/Firefox integration. Run `installer/Build-Companion.ps1 -Setup` on Windows with Inno Setup 6 to build an unsigned installer; `python installer/package.py` creates source/XPI/checksums. Draft release automation requires a matching existing tag, main, a private repo and explicit dispatch. Changes to protocol, installer or filesystem logic require native regression testing; changes to UI require simulated and actual-browser checks. Preserve extension ID and version consistency. No credentials or real user data belong in the repository.

## Distribution readiness

Before public release: complete the final provenance and third-party notices review for the maintainer-approved MIT license; verify Windows and standard Firefox compatibility, security boundaries, installer/onboarding, and safe companion updates; complete Mozilla review and signed-installation tests. Review Git history and release assets for personal information, credentials and metadata. Keep public claims aligned with actual results. See [signing](SIGNING.md) and [testing](TESTING.md).

The standard Firefox test uses Selenium/GeckoDriver with a disposable headless browser profile on an isolated Windows test runner. Build the XPI, install the matching companion, set `ZEN_FIREFOX_TEST=1` and run `python tests/firefox_native_smoke.py`. Do not point WebDriver at an existing personal profile. This tests the actual extension and native messaging path, not Zen-specific UI or signing.
