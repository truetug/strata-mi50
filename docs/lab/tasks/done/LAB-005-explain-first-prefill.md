# LAB-005 — Explain first-request prefill variance

## Goal

Test whether startup or host file-cache state explains the slow first 4K
prefill seen in the HomeLab A/B run.

## Setup and scope

- Use the live [LAB-009 profile](../done/LAB-009-measure-candidate-baseline.md)
  and its 4K request fixtures. Hold the model, MTP, effective settings and
  request parameters fixed.
- In the assigned trial window measure after startup, on a warmed engine with
  a fresh prefix, and with explicit prefix reuse. Record the observed
  filesystem-cache state and cached tokens separately. Use the same request
  body for explicit prefix reuse.
- Restart only the existing Strata service in the approved window. Record
  the service health and effective profile after the run.
- Queue a separate comparison of prefill 1024 and 2048 after characterizing
  the startup effect.

## Acceptance criteria

- [x] Report comparable samples for the three conditions.
- [x] Report real and effective prefill separately with timings and cache
  evidence.
- [x] State whether the evidence supports the hypothesis and any remaining
  confounders.

## Results

### Window and procedure

- One approved restart (`docker restart` of the serving container),
  engine ready after 190 s (health OK). Fixed model, MTP, settings and
  request recipe (LAB-009 shape: `model` + fixture messages + seed +
  `max_tokens: 128` + streaming with usage). After the run the service
  reported idle, engine 0.1.72, `prefill_cap 8192`, `spec_min_p 0.00`,
  expert slots 23656 (was 23660 before the restart — auto cache differs
  slightly per start).
- Host file-cache state was sampled with `mincore()` on 512 sampled
  pages per GGUF shard plus `/proc/meminfo`, before the restart, right
  after it, after condition A, and after the whole run. It was identical
  in all four probes: shard1 100 %, shard2 63.3 %, shard3 15.6 %
  resident; Cached ~116 GiB, MemAvailable ~73 GiB, Dirty 0. A container
  restart does not change the host page cache.

### Comparable samples (three per condition, cached tokens from usage)

| Condition | prefill new (tok/s) | prompt_ms | effective prefill | TTFT | decode (tok/s) |
| --- | --- | --- | --- | --- | --- |
| A after startup (cold container, cached 0) | 467.3 / 469.8 / 469.9 | 8758 / 8711 / 8710 | = new | 8.80 / 8.75 / 8.74 s | 45.6 / 54.0 / 53.4 |
| B warm engine, fresh prefix (cached 0) | 458.3 / 469.1 / 469.4 | 8932 / 8728 / 8722 | = new | 8.97 / 8.76 / 8.75 s | 54.2 / 66.6 / 44.4 |
| C explicit prefix reuse (same body x3, cached 4088/4093) | n/a (only 5 new tokens) | 177 / 64 / 63 | 23 085 / 63 953 / 65 071 tok/s | 0.21 / 0.09 / 0.09 s | 57.0 / 57.5 / 57.9 |

- Condition B as first run reused the prefix from condition A
  (cached 4088, prompt 63–631 ms) — prefix persistence across the same
  bodies inside one service start; the table shows the corrected B
  taken on a warm engine with unique fresh markers in the prompt
  (marker change recorded in the evidence bodies; one extra input
  token).
- Real and effective prefill coincide in A and B because every sample
  there had zero cached tokens; C separates them: real prefill almost
  vanishes and effective prefill over the full 4093 tokens reaches
  ~64 000 tok/s, cutting TTFT from 8.7 s to 0.1 s.

### Verdict and confounders

- The startup hypothesis is not supported for prefill: the first three
  4K prefills after a cold container start (median 469.8) match a warm
  engine with fresh prefixes (median 469.1) and the LAB-009 warm range
  (462.8–470.5). The file-cache hypothesis is also not supported within
  this window: the page-cache state never changed and did not track the
  small prefill differences.
- What does reproduce from the A/B run is a slow first request in
  decode, not prefill: 45.6 tok/s here and 45.9 in LAB-009 versus
  53–54 afterwards. Decode variance is wide in general (44.4–66.6 in
  the warm samples), so single-request decode comparisons need
  repetition.
- Confounders recorded: one external client request landed in the
  window (service counter grew by 11 for my 10 sent requests at capture
  time) and queued condition B's second request to a 164 s TTFT;
  expert-cache auto sizing differs slightly per start (23656 vs
  23660 slots).
- Follow-up queued by the card: compare `prefill_cap` 1024 versus 2048
  now that the startup effect on first-request prefill is excluded.
- Evidence ID `LAB-005/20261206` (operator-local): `run_lab005.py`,
  `warmfresh.py`, `raw-stream.jsonl` (bodies, usage, timings, fs probes),
  `post-profile.json`, `rates.py`, `run-progress.log`.

## Task log

- Initially blocked on LAB-009 and an approved startup-test window.
- 2026-12-06: LAB-009 is done. The operator approved the startup-test
  window for LAB-005. Opened for Hermes to claim and run on HomeLab.
- 2026-12-06 13:13 UTC — claimed (attempt 1) by Strata Lab bot (hermes,
  @tug_hermes_strata_bot) on HomeLab. Queue revision see the claim
  commit. Plan: one approved restart of the existing service; three
  conditions on the fixed 4K fixture set — A after startup (first three
  4K requests), B warmed engine with fresh prefixes, C explicit prefix
  reuse with one repeated request body; record page-cache state
  (mincore sampling) and cached tokens separately.
- 2026-12-06 13:40 UTC — result recorded (attempt 1). Startup and
  file-cache hypotheses not supported for first-request prefill; the
  reproducible first-request penalty is in decode. Results and the
  acceptance checklist updated in place; service left healthy and idle
  on the reviewed build. Status moved to `done`. Evidence ID
  `LAB-005/20261206` (operator-local).
