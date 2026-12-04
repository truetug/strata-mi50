# LAB-005 — Explain first-request prefill variance

## Goal

Test whether startup or host file-cache state explains the slow first 4K
prefill seen in the HomeLab A/B run.

## Setup and scope

- Start from LAB-009 and hold the model, MTP and request bodies fixed.
- In the assigned trial window measure after startup, on a warmed engine with
  a fresh prefix, and with explicit prefix reuse. Record the observed
  filesystem-cache state and cached tokens separately.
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

Blocked on LAB-009 and an approved startup-test window.
