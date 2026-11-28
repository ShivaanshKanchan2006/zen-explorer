# Testing and validation

## v1.0.1 — simulated UI acceptance

The development test suite ran in Linux/Chromium against a simulated native API, not a live Windows filesystem or Zen installation. The cumulative suite passed, including navigation, sorting, paging, pinned paths, history, clipboard workflows, transfers and cancellation, archive requests, previews, search, undo/redo, settings, accessibility and native read-session lifecycle. Long-path layouts and eight dialog types were tested at widths from 320 to 1764 pixels. JavaScript and Python syntax, package parity and source version checks passed.

## v1.0.0 — native Windows acceptance

All nine automated stages passed on one Windows machine. See [benchmark results and methodology](benchmarks/README.md). v1.0.1 retains the native logic apart from its version constant; it still requires its own Windows run, real-browser acceptance and signed-installation verification.

## Reproduce

Run `ReleaseCheck.cmd` on Windows with the matching installed helper, and follow [manual acceptance](../tests/FinalReleaseManual.md). Use disposable fixtures. For the simulated and static tests, see [development instructions](DEVELOPMENT.md). Raw reports can contain local environment details; do not upload them without reviewing and redacting them.
