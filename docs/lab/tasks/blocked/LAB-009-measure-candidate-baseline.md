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

Blocked on a verified LAB-003 cutover and the LAB-004 manifest.
