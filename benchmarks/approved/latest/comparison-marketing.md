# Plain Benchmark Comparison

- Generated: 2026-12-18T07:34:13.423Z
- Browser baseline: chromium
- Claim policy: marketing
- Claim gate: passed
- Environment: macOS 27.2.1, arm64, Mac16,8

## Summary

| Metric | Plain Text-Only | Chromium Pair | Plain Images | Chromium Pair |
| --- | ---: | ---: | ---: | ---: |
| Runs | 60 | 60 | 60 | 60 |
| Median load/render time | 399ms | 1.22s | 310ms | 1.22s |
| Median transfer bytes | 111.4 KB | 487.8 KB | 111.4 KB | 487.8 KB |
| Median requests | 1.0 | 18.5 | 1.0 | 18.5 |
| Median script bytes | 0 B | 38.0 KB | 0 B | 38.0 KB |
| Median resident memory after load | 41.70 MB | 407.00 MB | 54.88 MB | 407.00 MB |

## Evidence

- Required: 20+ URLs, 3+ iterations, 95%+ success rate
- Plain text-only: 20 URL(s), 3 iteration(s), 60/60 successful (100%)
- Plain images: 20 URL(s), 3 iteration(s), 60/60 successful (100%)
- Browser: 20 URL(s), 3 iteration(s), 60/60 successful (100%)
- Paired text-only comparison: 20 URL(s), 3 iteration(s), 60/60 successful (100%)
- Paired image comparison: 20 URL(s), 3 iteration(s), 60/60 successful (100%)
- Plain/browser capture skew: 0.0 hours
- Corpus: 20 URL(s), SHA-256 19f73cf74d3b260f683a4c63f587fb88f11da2c547f73f017b70c09a4cc5bcb7

## Environment

- Host: macOS 27.2.1, arm64, Mac16,8
- CPU: Apple M4 Pro (12 logical cores)
- Memory: 25769.80 MB
- Node: v26.15.0
- Swift: Apple Swift version 6.4.4 (swiftlang-6.4.4.3.6 clang-2100.5.3.3)
- Browser: chromium 148.0.7778.96
- Active network interfaces: en0
- Power: Now drawing from 'Battery Power'

## Claim Readiness

Approved:
- Across paired successful runs in this benchmark set, Plain text-only downloaded 77% fewer bytes than the 60-run Chromium baseline median.
- Across paired successful runs in this benchmark set, Plain text-only made 95% fewer requests than the Chromium baseline median.
- Across paired successful runs in this benchmark set, Plain text-only reached a rendered native document 67% sooner than Chromium full page load.
- Across paired successful runs in this benchmark set, Plain text-only used 90% less resident memory than Chromium after load.
- Across paired successful runs in this benchmark set, Plain with images downloaded 77% fewer bytes than the Chromium baseline median.
- Across paired successful runs in this benchmark set, Plain with images reached a rendered native document 75% sooner than Chromium full page load.
- Across paired successful runs in this benchmark set, Plain with images used 87% less resident memory than Chromium after load.
- Plain executed 0 page JavaScript by design.

Avoid broad unqualified claims such as "green," "eco-friendly," or "always faster." Use only claims approved by the gate, and cite benchmark URL set, date, machine, network, browser, and median values.
