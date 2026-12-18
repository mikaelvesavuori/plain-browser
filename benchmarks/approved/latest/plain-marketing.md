# Plain Benchmark Report

- Generated: 2026-12-18T07:30:06.186Z
- Iterations per mode: 3
- Successful runs: 120/120
- Methodology: each (URL, iteration) is benchmarked in a fresh process so resident memory reflects that page, not accumulated footprint across the suite.

These numbers are local measurements on this machine and network. Use them for comparative claims only when the browser baseline was captured under the same conditions.

## Plain Text-Only

- Median time to rendered document: 399ms
- Median HTML bytes: 108.7 KB
- Median image bytes: 0 B
- Median request count: 1.0
- Median CPU time: 216ms
- Median resident memory after load: 39.8 MB

## Plain Images

- Median time to rendered document: 310ms
- Median HTML bytes: 108.7 KB
- Median image bytes: 0 B
- Median request count: 1.0
- Median CPU time: 183ms
- Median resident memory after load: 52.3 MB

## Runs

| URL | Mode | Iteration | Success | Time | HTML | Images | Requests | CPU | Resident Memory | Quality |
| --- | --- | ---: | --- | ---: | ---: | ---: | ---: | ---: | ---: | --- |
| https://example.com | text-only | 1 | yes | 107ms | 577 B | 0 B | 1 | 36ms | 21.3 MB | weak |
| https://example.com | images | 1 | yes | 103ms | 577 B | 0 B | 1 | 8ms | 22.2 MB | weak |
| https://example.com | text-only | 2 | yes | 141ms | 577 B | 0 B | 1 | 24ms | 21.5 MB | weak |
| https://example.com | images | 2 | yes | 38ms | 577 B | 0 B | 1 | 7ms | 22.5 MB | weak |
| https://example.com | text-only | 3 | yes | 113ms | 577 B | 0 B | 1 | 22ms | 21.4 MB | weak |
| https://example.com | images | 3 | yes | 36ms | 577 B | 0 B | 1 | 7ms | 22.4 MB | weak |
| https://www.apple.com/newsroom/ | text-only | 1 | yes | 1581ms | 120.1 KB | 0 B | 1 | 163ms | 32.3 MB | strong |
| https://www.apple.com/newsroom/ | images | 1 | yes | 274ms | 120.1 KB | 0 B | 1 | 122ms | 40.7 MB | strong |
| https://www.apple.com/newsroom/ | text-only | 2 | yes | 220ms | 120.1 KB | 0 B | 1 | 137ms | 32.0 MB | strong |
| https://www.apple.com/newsroom/ | images | 2 | yes | 195ms | 120.1 KB | 0 B | 1 | 113ms | 40.1 MB | strong |
| https://www.apple.com/newsroom/ | text-only | 3 | yes | 321ms | 120.1 KB | 0 B | 1 | 150ms | 32.1 MB | strong |
| https://www.apple.com/newsroom/ | images | 3 | yes | 201ms | 120.1 KB | 0 B | 1 | 111ms | 40.1 MB | strong |
| https://www.swift.org/blog/ | text-only | 1 | yes | 205ms | 122.6 KB | 0 B | 1 | 92ms | 33.1 MB | strong |
| https://www.swift.org/blog/ | images | 1 | yes | 226ms | 122.6 KB | 0 B | 1 | 74ms | 38.3 MB | strong |
| https://www.swift.org/blog/ | text-only | 2 | yes | 167ms | 122.6 KB | 0 B | 1 | 87ms | 32.8 MB | strong |
| https://www.swift.org/blog/ | images | 2 | yes | 122ms | 122.6 KB | 0 B | 1 | 60ms | 37.7 MB | strong |
| https://www.swift.org/blog/ | text-only | 3 | yes | 154ms | 122.6 KB | 0 B | 1 | 90ms | 32.8 MB | strong |
| https://www.swift.org/blog/ | images | 3 | yes | 120ms | 122.6 KB | 0 B | 1 | 59ms | 37.7 MB | strong |
| https://www.swift.org/documentation/ | text-only | 1 | yes | 84ms | 521 B | 0 B | 1 | 29ms | 22.3 MB | weak |
| https://www.swift.org/documentation/ | images | 1 | yes | 56ms | 521 B | 0 B | 1 | 7ms | 23.1 MB | weak |
| https://www.swift.org/documentation/ | text-only | 2 | yes | 77ms | 521 B | 0 B | 1 | 28ms | 22.3 MB | weak |
| https://www.swift.org/documentation/ | images | 2 | yes | 48ms | 521 B | 0 B | 1 | 6ms | 23.1 MB | weak |
| https://www.swift.org/documentation/ | text-only | 3 | yes | 76ms | 521 B | 0 B | 1 | 28ms | 22.3 MB | weak |
| https://www.swift.org/documentation/ | images | 3 | yes | 53ms | 521 B | 0 B | 1 | 6ms | 23.1 MB | weak |
| https://blog.rust-lang.org/ | text-only | 1 | yes | 302ms | 97.4 KB | 0 B | 1 | 228ms | 31.4 MB | strong |
| https://blog.rust-lang.org/ | images | 1 | yes | 286ms | 97.4 KB | 0 B | 1 | 192ms | 37.6 MB | strong |
| https://blog.rust-lang.org/ | text-only | 2 | yes | 266ms | 97.4 KB | 0 B | 1 | 223ms | 31.3 MB | strong |
| https://blog.rust-lang.org/ | images | 2 | yes | 219ms | 97.4 KB | 0 B | 1 | 183ms | 37.4 MB | strong |
| https://blog.rust-lang.org/ | text-only | 3 | yes | 368ms | 97.4 KB | 0 B | 1 | 236ms | 31.7 MB | strong |
| https://blog.rust-lang.org/ | images | 3 | yes | 227ms | 97.4 KB | 0 B | 1 | 184ms | 38.0 MB | strong |
| https://www.rust-lang.org/learn | text-only | 1 | yes | 470ms | 17.2 KB | 0 B | 1 | 128ms | 30.9 MB | strong |
| https://www.rust-lang.org/learn | images | 1 | yes | 146ms | 17.2 KB | 0 B | 1 | 67ms | 35.2 MB | strong |
| https://www.rust-lang.org/learn | text-only | 2 | yes | 181ms | 17.2 KB | 0 B | 1 | 95ms | 30.8 MB | strong |
| https://www.rust-lang.org/learn | images | 2 | yes | 191ms | 17.2 KB | 0 B | 1 | 72ms | 35.0 MB | strong |
| https://www.rust-lang.org/learn | text-only | 3 | yes | 175ms | 17.2 KB | 0 B | 1 | 88ms | 31.6 MB | strong |
| https://www.rust-lang.org/learn | images | 3 | yes | 147ms | 17.2 KB | 0 B | 1 | 66ms | 35.7 MB | strong |
| https://go.dev/blog/ | text-only | 1 | yes | 393ms | 30.4 KB | 0 B | 1 | 132ms | 32.8 MB | strong |
| https://go.dev/blog/ | images | 1 | yes | 348ms | 30.4 KB | 0 B | 1 | 111ms | 38.8 MB | strong |
| https://go.dev/blog/ | text-only | 2 | yes | 686ms | 30.4 KB | 0 B | 1 | 138ms | 32.8 MB | strong |
| https://go.dev/blog/ | images | 2 | yes | 436ms | 30.4 KB | 0 B | 1 | 112ms | 38.7 MB | strong |
| https://go.dev/blog/ | text-only | 3 | yes | 511ms | 30.4 KB | 0 B | 1 | 138ms | 32.7 MB | strong |
| https://go.dev/blog/ | images | 3 | yes | 329ms | 30.4 KB | 0 B | 1 | 109ms | 38.5 MB | strong |
| https://docs.python.org/3/tutorial/ | text-only | 1 | yes | 202ms | 36.4 KB | 0 B | 1 | 127ms | 35.8 MB | strong |
| https://docs.python.org/3/tutorial/ | images | 1 | yes | 131ms | 36.4 KB | 0 B | 1 | 93ms | 47.5 MB | strong |
| https://docs.python.org/3/tutorial/ | text-only | 2 | yes | 173ms | 36.4 KB | 0 B | 1 | 123ms | 35.8 MB | strong |
| https://docs.python.org/3/tutorial/ | images | 2 | yes | 131ms | 36.4 KB | 0 B | 1 | 91ms | 47.3 MB | strong |
| https://docs.python.org/3/tutorial/ | text-only | 3 | yes | 161ms | 36.4 KB | 0 B | 1 | 122ms | 35.7 MB | strong |
| https://docs.python.org/3/tutorial/ | images | 3 | yes | 129ms | 36.4 KB | 0 B | 1 | 91ms | 47.3 MB | strong |
| https://developer.mozilla.org/en-US/docs/Web/HTML | text-only | 1 | yes | 417ms | 183.2 KB | 0 B | 1 | 299ms | 61.2 MB | strong |
| https://developer.mozilla.org/en-US/docs/Web/HTML | images | 1 | yes | 312ms | 183.2 KB | 0 B | 1 | 264ms | 89.4 MB | strong |
| https://developer.mozilla.org/en-US/docs/Web/HTML | text-only | 2 | yes | 352ms | 183.2 KB | 0 B | 1 | 303ms | 61.6 MB | strong |
| https://developer.mozilla.org/en-US/docs/Web/HTML | images | 2 | yes | 310ms | 183.2 KB | 0 B | 1 | 262ms | 89.7 MB | strong |
| https://developer.mozilla.org/en-US/docs/Web/HTML | text-only | 3 | yes | 352ms | 183.2 KB | 0 B | 1 | 298ms | 61.5 MB | strong |
| https://developer.mozilla.org/en-US/docs/Web/HTML | images | 3 | yes | 307ms | 183.2 KB | 0 B | 1 | 263ms | 89.8 MB | strong |
| https://developer.mozilla.org/en-US/docs/Web/CSS | text-only | 1 | yes | 743ms | 320.1 KB | 0 B | 1 | 695ms | 124.9 MB | strong |
| https://developer.mozilla.org/en-US/docs/Web/CSS | images | 1 | yes | 698ms | 320.1 KB | 0 B | 1 | 649ms | 220.4 MB | strong |
| https://developer.mozilla.org/en-US/docs/Web/CSS | text-only | 2 | yes | 734ms | 320.1 KB | 0 B | 1 | 685ms | 124.6 MB | strong |
| https://developer.mozilla.org/en-US/docs/Web/CSS | images | 2 | yes | 697ms | 320.1 KB | 0 B | 1 | 647ms | 220.3 MB | strong |
| https://developer.mozilla.org/en-US/docs/Web/CSS | text-only | 3 | yes | 746ms | 320.1 KB | 0 B | 1 | 697ms | 125.2 MB | strong |
| https://developer.mozilla.org/en-US/docs/Web/CSS | images | 3 | yes | 699ms | 320.1 KB | 0 B | 1 | 643ms | 221.3 MB | strong |
| https://web.dev/articles/fast | text-only | 1 | yes | 1099ms | 149.5 KB | 0 B | 1 | 283ms | 46.1 MB | strong |
| https://web.dev/articles/fast | images | 1 | yes | 1229ms | 149.5 KB | 0 B | 1 | 249ms | 66.5 MB | strong |
| https://web.dev/articles/fast | text-only | 2 | yes | 1258ms | 149.5 KB | 0 B | 1 | 289ms | 46.4 MB | strong |
| https://web.dev/articles/fast | images | 2 | yes | 979ms | 149.5 KB | 0 B | 1 | 234ms | 66.8 MB | strong |
| https://web.dev/articles/fast | text-only | 3 | yes | 1310ms | 149.5 KB | 0 B | 1 | 285ms | 46.0 MB | strong |
| https://web.dev/articles/fast | images | 3 | yes | 969ms | 149.5 KB | 0 B | 1 | 251ms | 66.5 MB | strong |
| https://www.rfc-editor.org/rfc/rfc9110.html | text-only | 1 | yes | 4706ms | 1.1 MB | 0 B | 1 | 4453ms | 440.8 MB | strong |
| https://www.rfc-editor.org/rfc/rfc9110.html | images | 1 | yes | 4654ms | 1.1 MB | 0 B | 1 | 4519ms | 587.4 MB | strong |
| https://www.rfc-editor.org/rfc/rfc9110.html | text-only | 2 | yes | 4797ms | 1.1 MB | 0 B | 1 | 4492ms | 437.6 MB | strong |
| https://www.rfc-editor.org/rfc/rfc9110.html | images | 2 | yes | 4634ms | 1.1 MB | 0 B | 1 | 4495ms | 587.6 MB | strong |
| https://www.rfc-editor.org/rfc/rfc9110.html | text-only | 3 | yes | 4767ms | 1.1 MB | 0 B | 1 | 4492ms | 437.4 MB | strong |
| https://www.rfc-editor.org/rfc/rfc9110.html | images | 3 | yes | 4690ms | 1.1 MB | 0 B | 1 | 4540ms | 583.3 MB | strong |
| https://www.w3.org/TR/WCAG22/ | text-only | 1 | yes | 1164ms | 500.4 KB | 0 B | 1 | 1077ms | 146.0 MB | strong |
| https://www.w3.org/TR/WCAG22/ | images | 1 | yes | 1101ms | 500.4 KB | 0 B | 1 | 1046ms | 213.8 MB | strong |
| https://www.w3.org/TR/WCAG22/ | text-only | 2 | yes | 1146ms | 500.4 KB | 0 B | 1 | 1085ms | 145.6 MB | strong |
| https://www.w3.org/TR/WCAG22/ | images | 2 | yes | 1088ms | 500.4 KB | 0 B | 1 | 1039ms | 212.1 MB | strong |
| https://www.w3.org/TR/WCAG22/ | text-only | 3 | yes | 1136ms | 500.4 KB | 0 B | 1 | 1069ms | 145.1 MB | strong |
| https://www.w3.org/TR/WCAG22/ | images | 3 | yes | 1089ms | 500.4 KB | 0 B | 1 | 1039ms | 211.9 MB | strong |
| https://www.sqlite.org/whentouse.html | text-only | 1 | yes | 910ms | 20.7 KB | 0 B | 1 | 93ms | 30.3 MB | strong |
| https://www.sqlite.org/whentouse.html | images | 1 | yes | 622ms | 20.7 KB | 0 B | 1 | 65ms | 34.0 MB | strong |
| https://www.sqlite.org/whentouse.html | text-only | 2 | yes | 679ms | 20.7 KB | 0 B | 1 | 107ms | 31.0 MB | strong |
| https://www.sqlite.org/whentouse.html | images | 2 | yes | 621ms | 20.7 KB | 0 B | 1 | 80ms | 34.8 MB | strong |
| https://www.sqlite.org/whentouse.html | text-only | 3 | yes | 673ms | 20.7 KB | 0 B | 1 | 92ms | 30.3 MB | strong |
| https://www.sqlite.org/whentouse.html | images | 3 | yes | 624ms | 20.7 KB | 0 B | 1 | 77ms | 34.0 MB | strong |
| https://www.postgresql.org/docs/current/tutorial.html | text-only | 1 | yes | 943ms | 17.4 KB | 0 B | 1 | 122ms | 30.2 MB | strong |
| https://www.postgresql.org/docs/current/tutorial.html | images | 1 | yes | 865ms | 17.4 KB | 0 B | 1 | 86ms | 34.5 MB | strong |
| https://www.postgresql.org/docs/current/tutorial.html | text-only | 2 | yes | 397ms | 17.4 KB | 0 B | 1 | 118ms | 30.8 MB | strong |
| https://www.postgresql.org/docs/current/tutorial.html | images | 2 | yes | 204ms | 17.4 KB | 0 B | 1 | 68ms | 35.0 MB | strong |
| https://www.postgresql.org/docs/current/tutorial.html | text-only | 3 | yes | 395ms | 17.4 KB | 0 B | 1 | 113ms | 30.4 MB | strong |
| https://www.postgresql.org/docs/current/tutorial.html | images | 3 | yes | 275ms | 17.4 KB | 0 B | 1 | 82ms | 34.7 MB | strong |
| https://en.wikipedia.org/wiki/World_Wide_Web | text-only | 1 | yes | 2152ms | 657.1 KB | 0 B | 1 | 1910ms | 177.9 MB | strong |
| https://en.wikipedia.org/wiki/World_Wide_Web | images | 1 | yes | 2559ms | 657.1 KB | 200.9 KB | 4 | 1916ms | 261.1 MB | strong |
| https://en.wikipedia.org/wiki/World_Wide_Web | text-only | 2 | yes | 2018ms | 657.1 KB | 0 B | 1 | 1876ms | 176.8 MB | strong |
| https://en.wikipedia.org/wiki/World_Wide_Web | images | 2 | yes | 2393ms | 657.1 KB | 200.9 KB | 4 | 1871ms | 258.8 MB | strong |
| https://en.wikipedia.org/wiki/World_Wide_Web | text-only | 3 | yes | 2007ms | 657.1 KB | 0 B | 1 | 1870ms | 176.7 MB | strong |
| https://en.wikipedia.org/wiki/World_Wide_Web | images | 3 | yes | 2319ms | 657.1 KB | 200.9 KB | 4 | 1885ms | 263.9 MB | strong |
| https://en.wikipedia.org/wiki/Web_browser | text-only | 1 | yes | 1379ms | 412.0 KB | 0 B | 1 | 1252ms | 128.8 MB | strong |
| https://en.wikipedia.org/wiki/Web_browser | images | 1 | yes | 1338ms | 412.0 KB | 0 B | 1 | 1223ms | 194.7 MB | strong |
| https://en.wikipedia.org/wiki/Web_browser | text-only | 2 | yes | 1501ms | 412.0 KB | 0 B | 1 | 1282ms | 128.6 MB | strong |
| https://en.wikipedia.org/wiki/Web_browser | images | 2 | yes | 1301ms | 412.0 KB | 0 B | 1 | 1191ms | 194.5 MB | strong |
| https://en.wikipedia.org/wiki/Web_browser | text-only | 3 | yes | 1462ms | 412.0 KB | 0 B | 1 | 1273ms | 129.0 MB | strong |
| https://en.wikipedia.org/wiki/Web_browser | images | 3 | yes | 1307ms | 412.0 KB | 0 B | 1 | 1200ms | 195.1 MB | strong |
| https://www.eff.org/deeplinks | text-only | 1 | yes | 469ms | 54.3 KB | 0 B | 1 | 275ms | 58.4 MB | strong |
| https://www.eff.org/deeplinks | images | 1 | yes | 275ms | 54.3 KB | 0 B | 1 | 220ms | 72.0 MB | strong |
| https://www.eff.org/deeplinks | text-only | 2 | yes | 398ms | 54.3 KB | 0 B | 1 | 269ms | 58.4 MB | strong |
| https://www.eff.org/deeplinks | images | 2 | yes | 271ms | 54.3 KB | 0 B | 1 | 219ms | 71.8 MB | strong |
| https://www.eff.org/deeplinks | text-only | 3 | yes | 399ms | 54.3 KB | 0 B | 1 | 266ms | 58.5 MB | strong |
| https://www.eff.org/deeplinks | images | 3 | yes | 280ms | 54.3 KB | 0 B | 1 | 223ms | 71.9 MB | strong |
| https://www.cloudflare.com/learning/performance/why-site-speed-matters/ | text-only | 1 | yes | 690ms | 251.3 KB | 0 B | 1 | 359ms | 43.8 MB | strong |
| https://www.cloudflare.com/learning/performance/why-site-speed-matters/ | images | 1 | yes | 343ms | 251.3 KB | 0 B | 1 | 294ms | 57.6 MB | strong |
| https://www.cloudflare.com/learning/performance/why-site-speed-matters/ | text-only | 2 | yes | 381ms | 251.3 KB | 0 B | 1 | 330ms | 43.8 MB | strong |
| https://www.cloudflare.com/learning/performance/why-site-speed-matters/ | images | 2 | yes | 337ms | 251.3 KB | 0 B | 1 | 293ms | 58.1 MB | strong |
| https://www.cloudflare.com/learning/performance/why-site-speed-matters/ | text-only | 3 | yes | 390ms | 251.3 KB | 0 B | 1 | 335ms | 43.9 MB | strong |
| https://www.cloudflare.com/learning/performance/why-site-speed-matters/ | images | 3 | yes | 346ms | 251.3 KB | 0 B | 1 | 300ms | 57.1 MB | strong |
| https://www.kernel.org/doc/html/latest/process/howto.html | text-only | 1 | yes | 350ms | 44.4 KB | 0 B | 1 | 210ms | 54.2 MB | strong |
| https://www.kernel.org/doc/html/latest/process/howto.html | images | 1 | yes | 210ms | 44.4 KB | 0 B | 1 | 170ms | 64.9 MB | strong |
| https://www.kernel.org/doc/html/latest/process/howto.html | text-only | 2 | yes | 248ms | 44.4 KB | 0 B | 1 | 197ms | 54.0 MB | strong |
| https://www.kernel.org/doc/html/latest/process/howto.html | images | 2 | yes | 211ms | 44.4 KB | 0 B | 1 | 170ms | 64.6 MB | strong |
| https://www.kernel.org/doc/html/latest/process/howto.html | text-only | 3 | yes | 244ms | 44.4 KB | 0 B | 1 | 195ms | 54.2 MB | strong |
| https://www.kernel.org/doc/html/latest/process/howto.html | images | 3 | yes | 310ms | 44.4 KB | 0 B | 1 | 183ms | 64.9 MB | strong |

## Claim-Safe Language

- Plain executes 0 page JavaScript by design.
- Plain avoids live web-app rendering and converts pages into a native document model.
- In text-only mode, Plain fetches no page images.
- Resource and energy claims should cite the benchmark set, date, hardware, browser baseline, and median values.
