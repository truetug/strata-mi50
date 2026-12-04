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

- [x] Record the inspection date, hardware, available resources, and Strata
  and ROCm versions. Identify fields that could not be verified and why.
- [x] Record the visible model, quantization, and inference settings, or state
  which identifiers the benchmark task still needs.
- [x] Record what was inspected and any condition that could affect a
  benchmark, such as GPU contention or low disk space.

## Inventory result (2026-12-04, read-only inspection around 12:00 UTC)

### Hardware

- HomeLab runs Ubuntu 22.04.5 LTS.
- CPU: Intel i5-14600KF, 20 threads, up to 5.3 GHz.
- RAM: 64 GB DDR5 (2 x 32 GB Kingston, rated 4800 MT/s, running 3600 MT/s), 4 GB swap. About 19 GB used at inspection.
- GPUs: 2 x AMD Vega 20 (Instinct MI50 32 GB, gfx906, device 0x66a1). Both link up at PCIe 16 GT/s x16 (`LnkSta` verified).
- Disk: system filesystem 127 GB free (71% used). Model filesystem 37 GB free (84% used).

### Software

- Engine runs in Docker via a host wrapper. ROCm 7.14 gfx906-patched packages (`7.14.0-gfx906+20261018172427`), HIP 7.14.60850, rocm-smi-lib 7.8.0. Host `amdgpu` module is loaded; its driver version string was not readable (not verified).
- Running engine: Strata 0.1.69 (`/metrics`). The inspected source checkout was `b28ca95e3e6847f2d5e317994f253b66716deeaa` (`v0.2.22`) with a local change in `engine/include/strata/platform/hip_compat/strata_hip.h`. The running binary and the source change still need independent identification for a reproducible build.
- llama.cpp pinned at `3cf03257f219afbe7334045ff7c6a06ac68c627d` (matches the repository pin).
- Server: packaged Python Terminal with the Strata engine selected.
- Vision: `strata-vision` build dated 2026-11-23, mmproj BF16, CPU mode, 16 threads.

### Model and effective inference settings

- Model `qwen3.8-flash-next`, status `loaded`: Qwen3.8-Flash-Next-UD IQ4_XS, 3-shard GGUF (88 GB), expert pack `pack-iq4xs` (1.4 GB), MTP runtime dir, `expert-profile.bin`.
- From `strata-serve.json` and `/metrics`: max context 262144; KV int8; `--mmap-experts`, expert cache auto with 22803/24576 resident expert slots (51.6 GiB, primary 26.5 GiB); layer-split 24; prefill cap 1024, 2 pipeline stages; MTP drafting (`--spec 4` passed, engine reports `spec 6`, `mtp_max 4`, `lookup 3`), `spec_min_p 0.50`; `pcie_frac 0.15`; conversation cache 8 GiB / 4 slots.
- At idle, ROCm reported 31.38 GiB and 31.17 GiB used of 31.98 GiB available per card. The engine reported 884 MiB free in its metrics. Both GPUs showed 0% utilization.

### Conditions affecting a benchmark

- The engine was idle at inspection, with 40 requests served since start. Other inference clients and background workloads may affect a benchmark.
- Still needed for a repeatable benchmark: exact binary and local patch identity, Hugging Face model revision, and per-file SHA-256 for the IQ4_XS shards. The host amdgpu driver version was also unverified.
- HomeLab evidence ID `LAB-001/20261204`: `hw.txt`, `gpu.txt`, and `strata.txt`.

## Task log

### 2026-12-04 11:57:17 UTC — claim committed (attempt 1)

- Worker: Strata Lab bot on HomeLab.
- Queue revision: `7e9209a87b5439b4aead937649d351afef4b072b` (branch `tug/strata-lab`).
- Status moved to `in-progress`; read-only inspection started.

### 2026-12-04 12:01:00 UTC — result committed (attempt 1)

- Read-only inspection completed; result appended above. No workloads or
  configuration were changed.
- Status moved to `done`.
