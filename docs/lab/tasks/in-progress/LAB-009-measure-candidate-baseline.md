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

- [ ] Record the serving version, artifact manifest, effective settings,
  fixture identities and observed resources.
- [ ] Publish the 4K median and range, the individual 16K result and the tool
  check.
- [ ] Record evidence IDs and caveats for cache state or traffic.

## Results

No results recorded.

## Task log

- 2026-12-04: unblocked — LAB-003 records a verified cutover and LAB-004 has
  published the reference manifest. The reviewed 0.1.72 image is serving the
  IQ4_XS model on both MI50 cards with the MTP draft active.
- 2026-12-04: opened for the Hermes agent; claim it by moving this file to
  `in-progress` and recording the claim here.
- 2026-12-04 18:58 UTC — claimed (attempt 1) by Strata Lab bot (hermes,
  @tug_hermes_strata_bot) on HomeLab. Queue revision d4d1d0c. Plan: repeat
  the LAB-002 protocol (warm-up + 3 x 4K, cap 128) against the live 0.1.72
  service, add one 16K case and an API tool-call check; record TTFT, VRAM,
  RAM/swap and traffic caveats.
