# Native benchmark evidence — v1.0.0

The CSV files here are from the owner's Windows release-validation report. Only numeric/scenario CSVs are included; raw logs, environment reports and local paths are excluded. All nine stages passed. The baseline is v1.0.0, not v1.0.1. The latter retains the native logic except the version constant but needs a fresh run.

Cold listing includes process startup and shutdown. Warm listing reuses the native read connection. Each folder benchmark has seven listing samples; the 32 MiB same-volume transfer benchmark has two runs per mode and verifies hashes independently. Timings vary with hardware, cache and system load. Working set and private memory are for the native process, not the browser. See the CSVs and `tests/FinalPerformanceManual.md` for reproducibility.
