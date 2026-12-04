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

- [ ] Record the running build, model, execution settings, workload and
  observation window. Name any missing identifiers needed for the A/B run.
- [ ] Record the three measured requests, with per-request timing and token
  counts from an identifiable source. Report the median new-token prefill and
  decode rates, and report effective prefill separately when calculable.
- [ ] Record any cache reuse, failures and background activity that limits
  the comparison. Link the evidence ID and filenames in the result.

## Results

No results recorded.

## Task log

### 2026-12-04 12:55 UTC — claimed (attempt 1)

- Worker: Strata Lab bot (hermes, @tug_hermes_strata_bot) on HomeLab.
- Queue revision: 4ab2971 (branch `tug/strata-lab`).
- Status moved to `in-progress`. Measurement plan per the card: `warmup`
  plus `performance-prompt-4k-r1..r3` fixtures, one request at a time,
  cap 128 tokens, against the running service only.
