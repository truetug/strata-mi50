# LAB-001 — Inventory the HomeLab inference host

## Goal

Record the installed Strata and MI50 setup so the next task can define a
repeatable prefill and decode benchmark.

## Setup and scope

- Target the HomeLab machine running Strata on MI50. Use the operator-provided
  host access instructions or the confirmed local HomeLab session.
- Use read-only inspection. Check the visible GPUs and VRAM, CPU, RAM capacity
  and memory rate if available, ROCm version, free disk space, and current
  GPU and service activity. Record the Strata source revision, engine version,
  model and quantization, and effective inference settings if visible.
- Keep the summary in this file. Keep any raw evidence under the operator's
  local evidence location. Omit keys and private connection details from the
  shared summary.
- Leave running workloads and configuration in place. If the machine or
  access cannot be confirmed, record the missing prerequisite and move the
  task to `blocked`.

## Acceptance criteria

- [ ] Record the inspection date, hardware, available resources, and Strata
  and ROCm versions. Identify fields that could not be verified and why.
- [ ] Record the visible model, quantization, and inference settings, or state
  which identifiers the benchmark task still needs.
- [ ] Record what was inspected and any condition that could affect a
  benchmark, such as GPU contention or low disk space.

## Task log

### 2026-12-04 11:57 UTC — claimed (attempt 1)

- Worker: Strata Lab bot (hermes, @tug_hermes_strata_bot) on HomeLab.
- Source revision: 7e9209a87b5439b4aead937649d351afef4b072b (branch `tug/strata-lab`).
- Status moved to `in-progress`; read-only inspection started.
