#!/usr/bin/env node
// Runs PlainBench once per (URL, iteration) in a FRESH process, then merges the
// per-iteration reports into one report compatible with compare.mjs and
// publish-approved.mjs. This keeps resident-memory measurements honest: the
// old single-process sweep accumulated footprint across all 120 runs, so the
// "after load" value for late runs reflected every page that came before, not
// the page being measured.
//
// Timing comparability is preserved because PlainBench measures from inside
// loadWithMetrics(), excluding process startup. Iterations and URLs run
// sequentially on purpose — parallelism would skew timing and memory numbers.

import fs from "node:fs/promises";
import os from "node:os";
import path from "node:path";
import { execFile } from "node:child_process";
import { promisify } from "node:util";

const execFileAsync = promisify(execFile);
const root = path.resolve(new URL("..", import.meta.url).pathname);

const options = parseArgs(process.argv.slice(2));
const urls = await loadURLs(options.urlsFile);
if (urls.length === 0) {
  console.error(`No URLs found in ${options.urlsFile}`);
  process.exit(1);
}

const suiteStartedAt = new Date();
const tmpDir = await fs.mkdtemp(path.join(os.tmpdir(), "plain-benchmark-"));
const merged = [];

try {
  let position = 0;
  for (const url of urls) {
    for (let iteration = 1; iteration <= options.iterations; iteration += 1) {
      position += 1;
      const partPath = path.join(tmpDir, `part-${String(position).padStart(4, "0")}.json`);
      console.log(`[${position}/${urls.length * options.iterations}] ${url} (iteration ${iteration})`);
      await execFileAsync(
        "swift",
        ["run", "PlainBench", "--", "--url", url, "--iterations", "1", "--mode", options.mode, "--out", partPath],
        { cwd: root, maxBuffer: 64 * 1024 * 1024 }
      );
      const part = JSON.parse(await fs.readFile(partPath, "utf8"));
      for (const result of part.results ?? []) {
        merged.push({ ...result, iteration });
      }
    }
  }
} finally {
  await fs.rm(tmpDir, { recursive: true, force: true });
}

const report = {
  generatedAt: suiteStartedAt.toISOString(),
  toolVersion: "1.0.0",
  iterations: options.iterations,
  results: merged,
};

await fs.mkdir(path.dirname(options.outputJSON), { recursive: true });
await fs.writeFile(options.outputJSON, JSON.stringify(report, null, 2));
await fs.writeFile(options.outputMarkdown, markdown(report));

const successes = report.results.filter((result) => result.success);
const times = successes.map((result) => result.totalMilliseconds).sort((a, b) => a - b);
const medianTime = times.length ? times[Math.floor(times.length / 2)] : 0;
console.log(`Wrote ${options.outputJSON}`);
console.log(`Wrote ${options.outputMarkdown}`);
console.log(`Median Plain time: ${formatMilliseconds(medianTime)} across ${successes.length} successful runs.`);

function parseArgs(args) {
  const options = {
    urlsFile: "benchmarks/urls-marketing.txt",
    iterations: 3,
    mode: "both",
    outputJSON: "benchmarks/results/plain-marketing.json",
  };

  for (let index = 0; index < args.length; index += 1) {
    const argument = args[index];
    const next = () => args[++index];
    switch (argument) {
      case "--":
        continue;
      case "--urls":
        options.urlsFile = next();
        break;
      case "--iterations": {
        const value = Number(next());
        if (!Number.isInteger(value) || value <= 0) throw new Error("--iterations must be a positive integer");
        options.iterations = value;
        break;
      }
      case "--mode":
        options.mode = next();
        break;
      case "--out":
        options.outputJSON = next();
        break;
      case "--help":
      case "-h":
        console.log("Usage: node benchmarks/run-isolated.mjs [--urls file] [--iterations n] [--mode text-only|images|both] [--out file.json]");
        process.exit(0);
      default:
        throw new Error(`Unknown option: ${argument}`);
    }
  }

  options.outputMarkdown = options.outputJSON.replace(/\.json$/, ".md");
  return options;
}

async function loadURLs(file) {
  const contents = await fs.readFile(file, "utf8");
  return contents
    .split("\n")
    .map((line) => line.trim())
    .filter((line) => line.length > 0 && !line.startsWith("#"));
}

function median(values) {
  if (values.length === 0) return 0;
  const sorted = [...values].sort((a, b) => a - b);
  const mid = Math.floor(sorted.length / 2);
  return sorted.length % 2 ? sorted[mid] : (sorted[mid - 1] + sorted[mid]) / 2;
}

function formatMilliseconds(value) {
  return `${Math.round(value)}ms`;
}

function formatBytes(bytes) {
  if (bytes >= 1024 * 1024) return `${(bytes / (1024 * 1024)).toFixed(1)} MB`;
  if (bytes >= 1024) return `${(bytes / 1024).toFixed(1)} KB`;
  return `${bytes} B`;
}

function escapePipe(value) {
  return String(value ?? "").replace(/\|/g, "\\|");
}

function markdown(report) {
  const lines = [];
  lines.push("# Plain Benchmark Report");
  lines.push("");
  lines.push(`- Generated: ${new Date(report.generatedAt).toISOString()}`);
  lines.push(`- Iterations per mode: ${report.iterations}`);
  lines.push(`- Successful runs: ${report.results.filter((result) => result.success).length}/${report.results.length}`);
  lines.push("- Methodology: each (URL, iteration) is benchmarked in a fresh process so resident memory reflects that page, not accumulated footprint across the suite.");
  lines.push("");
  lines.push("These numbers are local measurements on this machine and network. Use them for comparative claims only when the browser baseline was captured under the same conditions.");
  lines.push("");

  for (const mode of ["text-only", "images"]) {
    const values = report.results.filter((result) => result.mode === mode && result.success);
    if (values.length === 0) continue;
    lines.push(`## Plain ${mode === "text-only" ? "Text-Only" : "Images"}`);
    lines.push("");
    lines.push(`- Median time to rendered document: ${formatMilliseconds(median(values.map((r) => r.totalMilliseconds)))}`);
    lines.push(`- Median HTML bytes: ${formatBytes(Math.round(median(values.map((r) => r.htmlBytes))))}`);
    lines.push(`- Median image bytes: ${formatBytes(Math.round(median(values.map((r) => r.imageBytes))))}`);
    lines.push(`- Median request count: ${median(values.map((r) => r.requestCount)).toFixed(1)}`);
    lines.push(`- Median CPU time: ${formatMilliseconds(median(values.map((r) => r.cpuUserMilliseconds + r.cpuSystemMilliseconds)))}`);
    lines.push(`- Median resident memory after load: ${formatBytes(Math.round(median(values.map((r) => r.residentBytesAfter))))}`);
    lines.push("");
  }

  lines.push("## Runs");
  lines.push("");
  lines.push("| URL | Mode | Iteration | Success | Time | HTML | Images | Requests | CPU | Resident Memory | Quality |");
  lines.push("| --- | --- | ---: | --- | ---: | ---: | ---: | ---: | ---: | ---: | --- |");
  for (const result of report.results) {
    const cpu = result.cpuUserMilliseconds + result.cpuSystemMilliseconds;
    lines.push(
      `| ${escapePipe(result.url)} | ${escapePipe(result.mode)} | ${result.iteration} | ${result.success ? "yes" : "no"} | ${formatMilliseconds(result.totalMilliseconds)} | ${formatBytes(result.htmlBytes)} | ${formatBytes(result.imageBytes)} | ${result.requestCount} | ${formatMilliseconds(cpu)} | ${formatBytes(result.residentBytesAfter)} | ${escapePipe(result.extractionQuality ?? result.error ?? "")} |`,
    );
  }

  lines.push("");
  lines.push("## Claim-Safe Language");
  lines.push("");
  lines.push("- Plain executes 0 page JavaScript by design.");
  lines.push("- Plain avoids live web-app rendering and converts pages into a native document model.");
  lines.push("- In text-only mode, Plain fetches no page images.");
  lines.push("- Resource and energy claims should cite the benchmark set, date, hardware, browser baseline, and median values.");
  lines.push("");
  return lines.join("\n");
}
