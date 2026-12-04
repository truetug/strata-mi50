# LAB-002 — Measure the current HomeLab Strata baseline

## Goal

Capture a short, repeatable prefill and decode baseline for the running
HomeLab Strata before a candidate build is tested. Use the existing IQ4_XS
model and MTP configuration reported in
[LAB-001](../done/LAB-001-inventory-inference-host.md).

## Setup and scope

- Use the existing local Strata service and its authorized client connection.
  Record the effective model and settings, engine version, device placement,
  and any identifiers already available for the binary, source patch, model
  revision, and GGUF files. Identify missing provenance explicitly.
- Keep this to one request at a time. Use a quiet window after the candidate
  image build has finished. Record any other traffic during the sample.
  If the endpoint is unavailable or a quiet window is unavailable, record
  the condition and move to `blocked`.
- Use the `warmup.json` and `performance-prompt-4k-r1.json` through
  `performance-prompt-4k-r3.json` fixtures under
  `terminal/bench/prompts/standard-v1/requests/`. Send their messages and
  seeds through the chat API, enable streaming with usage, and cap generation
  at 128 tokens per request. Preserve the active serving settings and record
  the exact request fields used so the candidate can repeat them. Exclude the
  warm-up from the reported measurements.
- Capture input, cached and generated token counts, prompt and decode
  durations, and per-request rates. Use the engine timing fields documented
  in `docs/BENCHMARK_PROTOCOL.md`. Report prefill from new tokens and
  effective prefill from all input tokens separately. Label any prefix reuse
  and identify which runs have zero cached tokens.
- Use only the running service. Leave drivers, workloads, configuration and
  caches in place. Keep raw requests and responses with the local evidence
  for this task and share a summary without credentials or private endpoints.

## Acceptance criteria

- [x] Record the running build, model, execution settings, workload and
  observation window. Name any missing identifiers needed for the A/B run.
- [x] Record the three measured requests, with per-request timing and token
  counts from an identifiable source. Report the median new-token prefill and
  decode rates, and report effective prefill separately when calculable.
- [x] Record any cache reuse, failures and background activity that limits
  the comparison. Link the evidence ID and filenames in the result.

## Results

### Running build, settings, workload, window

- Running service only (the candidate image was not started): engine
  0.1.69, same build as recorded in LAB-001 — source `b28ca95e3e68`
  (tag `v0.2.22`) with the local `strata_hip.h` patch (SHA-256 starts
  `e81dd57e000968d1`), llama.cpp pin `3cf03257f219`, ROCm 7.14 gfx906.
- Model `qwen3.8-flash-next` IQ4_XS, 2 x MI50 32 GB (layer-split 24),
  KV int8, context 262144, expert cache auto, prefill cap 1024, MTP
  drafting; active serving settings were not changed.
- Workload: standard-v1 fixtures `warmup` then
  `performance-prompt-4k-r1..r3` (seeds 1, 2, 3), sent as streaming chat
  completions with `stream_options.include_usage`, `max_tokens: 128`,
  `model: qwen3.8-flash-next`, and the fixture messages and seed only —
  no sampling overrides. One request at a time.
- Window: 2026-12-04 12:56:36Z to 12:57:23Z. The service-side request list
  grew by exactly these four requests (prompt tokens +12,354 = 75 +
  3 x 4,093), so there was no other traffic during the sample; both GPUs
  read 0% use before and after.
- Missing identifiers for the A/B run (unchanged from LAB-001): model
  Hugging Face revision and per-shard GGUF SHA-256; host amdgpu driver
  version (kernel-built-in, no version string).

### Measured requests

Source: engine `usage` + `timings` in the final streaming chunk of each
request (protocol field mapping); `total_s` is client wall clock.

| Request | seed | in | cached | read | out | finish | prompt_ms | prefill t/s | decode_ms | decode t/s | total_s |
| --- | ---: | ---: | ---: | ---: | ---: | --- | ---: | ---: | ---: | ---: | ---: |
| warmup (excluded) | 1 | 75 | 0 | 75 | 128 | length | 1705.0 | 44.0 | 2419.2 | 52.9 | 4.13 |
| performance-prompt-4k-r1 | 1 | 4093 | 0 | 4093 | 128 | length | 7824.6 | 523.1 | 2568.0 | 49.8 | 10.41 |
| performance-prompt-4k-r2 | 2 | 4093 | 0 | 4093 | 128 | length | 7791.6 | 525.3 | 2398.8 | 53.4 | 10.20 |
| performance-prompt-4k-r3 | 3 | 4093 | 0 | 4093 | 128 | length | 7820.3 | 523.4 | 2496.9 | 51.3 | 10.32 |

### Medians (three measured requests, warm-up excluded)

- New-token prefill: **523.4 tok/s** (523.1–525.3).
- Effective prefill: **523.4 tok/s** — identical to new-token prefill
  because all three measured requests reported `cached_tokens: 0`; no
  prefix reuse occurred (the protocol-allowed 54-token shared prefix was
  not served from cache).
- Decode: **51.3 tok/s** (49.8–53.4).

### Cache, failures, background

- No failures, no retries; all four requests ended `finish_reason=length`
  at the 128-token cap (decode rates are therefore time-to-cap, as the
  protocol expects for capped requests).
- Zero cached tokens on every request, so the effective and new-token
  prefill rates coincide; this baseline is cache-cold per prompt.
- Background stacks (immich, busy-*, open-webui) kept running; none sent
  requests in the window. No configuration, workload, or cache changes.

### Evidence (operator-local, HomeLab)

Evidence ID `LAB-002/20261204` under the operator's evidence directory:
`run_baseline.py` (runner), `raw-stream.jsonl` (sent fields and raw
usage/timings per request), `summary.json` (aggregate),
`pre-metrics.json` / `post-metrics.json` (service state),
`run-progress.log`. `raw-stream.jsonl` hash starts `7a7bb8bf3c3622f2`.

## Task log

### 2026-12-04 12:55 UTC — claimed (attempt 1)

- Worker: Strata Lab bot (hermes, @tug_hermes_strata_bot) on HomeLab.
- Queue revision: 4ab2971 (branch `tug/strata-lab`).
- Status moved to `in-progress`. Measurement plan per the card: `warmup`
  plus `performance-prompt-4k-r1..r3` fixtures, one request at a time,
  cap 128 tokens, against the running service only.

### 2026-12-04 13:00 UTC — result recorded (attempt 1)

- Baseline measured in a quiet window (12:56:36Z–12:57:23Z) against the
  running service; the candidate image was not started. Results and the
  acceptance checklist are updated in place.
- Medians: new-token prefill 523.4 tok/s, effective prefill 523.4 tok/s
  (all cached tokens were 0), decode 51.3 tok/s.
- Status moved to `done`. Evidence ID `LAB-002/20261204` (operator-local).
