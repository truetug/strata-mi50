# LAB-009 — Measure the live 0.1.72 reference

## Goal

Establish the serving baseline for all following profiling on the reviewed
MI50 image.

## Setup and scope

- Start after LAB-003 verifies the cutover and LAB-004 captures the input
  manifest. Use its IQ4_XS and MTP profile.
- In a quiet window repeat LAB-002, one warm-up and three 4K prompts with a
  128-token cap. Add a 16K case and a harmless Hermes tool check.
- Record real and effective prefill, decode, TTFT, per-card VRAM, RAM, swap
  and errors. Keep request bodies and raw timings in local evidence.

## Acceptance criteria

- [x] Record the serving version, artifact manifest, effective settings,
  fixture identities and observed resources.
- [x] Publish the 4K median and range, the individual 16K result and the tool
  check.
- [x] Record evidence IDs and caveats for cache state or traffic.

## Results

### Serving build, manifest, settings, fixtures

- Served model `qwen3.8-flash-next-unsloth-ud-iq4_xs`, engine version
  `0.1.72` (metrics and `/health`), the reviewed image from the LAB-004
  manifest (`strata-mi50:0.2.24-d9b4e0486`, engine binary
  `da17c77b…b8556b3`), context 262144. Endpoint: the container's published
  loopback port; authenticated (401 without the key during probing).
- Effective engine settings observed: KV int8; expert slots 23660/24576,
  cache 54647 MiB (primary 11951 / 27495 MiB); drafting MTP, `spec 6`
  (`mtp_max 4`, `lookup 3`), `spec_min_p 0.00`; `prefill_cap 8192`, 2
  stages; conversation cache 15872 MiB / 4 slots; `pcie_frac 0.15`; VRAM
  free 810 MiB; both MI50 cards with the layer split (per LAB-003).
- Differences from the stock LAB-002 baseline worth keeping in mind when
  comparing: `prefill_cap` 8192 versus 1024, `spec_min_p` 0.00 versus
  0.50, larger expert and conversation caches.
- Fixtures and the request recipe are the LAB-002 ones (identities in the
  LAB-004 manifest): warmup `d3365c57…`, 4K r1–r3
  `bda0e60c…`/`e898eec0…`/`6d3b3300…`, 16K r1 `06776ef3…`; same body
  shape (`model` + messages + seed + `max_tokens: 128` + streaming with
  usage).

### 4K median and range (three measured requests, warm-up excluded)

- New-token prefill: median **470.3 tok/s**, range 462.8–470.5.
- Effective prefill: median **470.3 tok/s** — identical again, every
  request had `cached_tokens = 0` (cache-cold per prompt, as in LAB-002).
- Decode: median **53.3 tok/s**, range 45.9–53.8 (r1 was the slow
  outlier; r2/r3 were 53.8/53.3).
- TTFT (client, first streamed chunk): median 8.74 s, range 8.74–8.89 s.
- Request totals (client wall clock): 11.09–11.65 s.

Per-request rates and raw timings are in the evidence
(`rates.txt`, `raw-stream.jsonl`, `summary.json`).

### 16K case (single, reported individually)

`performance-prompt-16k-r1`: input 16387, cached 0, output 128
(`finish_reason=length`). Prompt processing 24353.5 ms → prefill
**672.9 tok/s** (new and effective); decode 128 tokens in 6195.5 ms →
**20.7 tok/s**; TTFT 27.99 s; total 30.6 s. Decode at 16K context is
markedly slower than at 4K (20.7 versus ~53); recorded as observed, no
explanation attempted here.

### Tool check and errors

- API tool-call check: a harmless calculator request returned
  `finish_reason=tool_calls` with a valid call
  `calculator({"expr":"7*6"})` in 2.4 s (nothing was executed by the
  check itself; LAB-003 separately recorded a real Hermes terminal tool
  call on this build).
- No request failures and no retries in the sample. The only error-type
  lines in the container log since start are pre-window
  `Read-only file system: draft_vocab.bin` tracebacks (last at 17:16Z,
  the issue LAB-003 recorded as fixed), none during the sample.

### Resources and traffic caveats

- Per-card VRAM used stayed constant before/after: 32259 MiB (GPU0) and
  32156 MiB (GPU1); engine reports 810 MiB free. Host RAM used
  ~20 Gi/62 Gi, swap unchanged at 1.6 Gi; shared ~6.4 Gi.
- Quiet window confirmed: the service-side request list grew by exactly
  the six requests sent (five measurements + tool check); no third-party
  traffic during the sample.
- All requests cache-cold (`cached_tokens = 0`); the service had already
  served 20 requests before the sample (post-cutover warm state).
- For context against the stock LAB-002 baseline: prefill is about 10%
  slower (470.3 versus 523.4) and decode about 4% faster (53.3 versus
  51.3) at 4K, with the effective-settings differences noted above left
  uncontrolled; the strict A/B belongs to the follow-up tasks.
- Evidence ID `LAB-009/20261204` (operator-local): `run_lab009.py`,
  `raw-stream.jsonl`, `summary.json`, `pre-metrics.json`, `rates.py`,
  `rates.txt`, `run-progress.log`.

## Task log

- 2026-12-04: unblocked — LAB-003 records a verified cutover and LAB-004 has
  published the reference manifest. The reviewed 0.1.72 image is serving the
  IQ4_XS model on both MI50 cards with the MTP draft active.
- 2026-12-04: opened for the Hermes agent; claim it by moving this file to
  `in-progress` and recording the claim here.
- 2026-12-04 19:33 UTC — claimed (attempt 1) by Strata Lab bot (hermes,
  @tug_hermes_strata_bot) on HomeLab. Queue revision d4d1d0c. Plan: repeat
  the LAB-002 protocol (warm-up + 3 x 4K, cap 128) against the live 0.1.72
  service, add one 16K case and an API tool-call check; record TTFT, VRAM,
  RAM/swap and traffic caveats.
- 2026-12-04 19:45 UTC — result recorded (attempt 1). Measured in a quiet
  window against the live 0.1.72 service; results and the acceptance
  checklist are updated in place. 4K medians: prefill 470.3, decode
  53.3 tok/s, TTFT 8.74 s; 16K: prefill 672.9, decode 20.7 tok/s; tool
  check passed. Status moved to `done`. Evidence ID `LAB-009/20261204`
  (operator-local).
