# Approved Benchmark Evidence

This directory contains tracked evidence artifacts that passed Plain's marketing claim gate, including optional memory-use claims when the approved comparison contains resident-memory samples.

- `latest/` is the current approved evidence set used by `README.md`.
- Date-stamped directories preserve the approved evidence at the time it was published.
- Plain's resident-memory numbers are measured in an **isolated process per (URL, iteration)** via `benchmarks/run-isolated.mjs` (wired into `make bench-plain-marketing`). A single in-process sweep accumulates footprint across all runs and inflates later pages; earlier single-process evidence should not be compared against isolated-process numbers.

Regenerate and publish approved evidence with:

```sh
make bench-marketing
```

Power evidence is measured separately because `powermetrics` requires superuser privileges:

```sh
sudo make bench-power-measure
make bench-power-postprocess
```

The publishing steps refuse to write approved artifacts unless the relevant marketing gate passes.
