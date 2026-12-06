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

- [ ] Report comparable samples for the three conditions.
- [ ] Report real and effective prefill separately with timings and cache
  evidence.
- [ ] State whether the evidence supports the hypothesis and any remaining
  confounders.

## Results

No results recorded.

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
