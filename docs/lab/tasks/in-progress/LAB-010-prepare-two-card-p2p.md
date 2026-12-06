# LAB-010 — Prepare a two-card split and P2P trial

## Goal

Determine whether our two MI50 cards and the existing Qwen3.8-Flash-Next
UD-IQ4_XS model can start the experimental `strata-split-2` engine.
Prepare a controlled comparison of direct GPU exchange and exchange
through host RAM before any serving changes.

## Setup and scope

- Report the exact source revision and existing build target for a two-card
  gfx906 binary. Compare the current four-card image and launch config with
  the two-card target. List the minimum packaging changes still needed.
- Read the available model metadata and estimate per-card VRAM for experts,
  dense weights, and KV at 4K and 16K, plus the required host RAM. Record
  assumptions, source, and current capacity. Use metadata and existing
  manifests to keep I/O low.
- Write the two follow-up procedures. First, verify both directions in the
  actual HIP peer self-test, including data correctness and confirmation in
  the startup log. If it passes, compare the same `strata-split-2` build and
  model with verified peer exchange and `FNX_PEER=0`. Then compare the winning
  variant with the current `layer split` under the same practical workload.
  Specify control settings, warm-up, sample count, decode, TTFT, actual cache
  state, memory, and a response/tool check.
- This is preparation: read existing source and use read-only host inventory.
  A split-engine start or GPU probe needs its own operator window with both
  cards available.

## Acceptance criteria

- [ ] Pin the source, model and target and identify any compatibility
  blockers with evidence.
- [ ] Record the resource estimate and whether there is enough headroom to
  attempt the 4K and 16K cases.
- [ ] Document a runnable trial plan and the smallest necessary packaging
  patch, or state the blocker and the next check that would resolve it.

## Results

No results recorded.

## Task log

- 2026-12-06: opened for the Hermes worker to prepare the two-MI50 P2P trial.
- 2026-12-06T15:38Z: claimed by worker `hermes@homelab`, queue revision
  `1459cbd`. Read-only preflight: both MI50 cards are visible and responding
  (rocm-smi in the service container); VRAM on both is held by the running
  Strata service, so any GPU probe still needs its operator window.
  Preparation here is read-only and proceeds.
