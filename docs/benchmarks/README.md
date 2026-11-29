# Native benchmark evidence — v1.0.0

The CSV files here are from the owner's Windows release-validation report. Only numeric/scenario CSVs are included; raw logs, environment reports and local paths are excluded. All nine stages passed. The baseline is v1.0.0, not v1.0.1. The latter retains the native logic except the version constant but needs a fresh run.

Cold listing includes process startup and shutdown. Warm listing reuses the native read connection. Each folder benchmark has seven listing samples; the 32 MiB same-volume transfer benchmark has two runs per mode and verifies hashes independently. Timings vary with hardware, cache and system load. Working set and private memory are for the native process, not the browser. See the CSVs and `tests/FinalPerformanceManual.md` for reproducibility.

## v1.0.1 — native Windows acceptance

All nine stages passed (28.43 s combined). Cold listing averages: 107.71 ms (25 files), 116.29 ms (1,200 files); warm averages: 4.43 ms and 8.36 ms. Peak helper working set: 35.61 MiB. Ordinary/verified same-volume 32 MiB copy mean throughput: 270.44/175.84 MiB/s, all hashes matched. See the six sanitized CSVs in [v1.0.1](v1.0.1/). These are not v1.1.0 results or total browser latency/memory.
