# Native benchmark evidence — v1.0.0

The baseline is v1.0.0, not v1.0.1. The latter retains the native logic except the version constant but needs a fresh run. All nine stages passed; see summary.csv.

Cold listing includes process startup and shutdown. Warm listing reuses the native read connection. Each folder benchmark has seven listing samples; the 32 MiB same-volume transfer benchmark has two runs per mode and verifies hashes independently. Timings vary with hardware, cache and system load. Working set and private memory are for the native process, not the browser. Detailed CSVs and test scripts are pending the source import.
