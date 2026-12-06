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

- [x] Pin the source, model and target and identify any compatibility
  blockers with evidence.
- [x] Record the resource estimate and whether there is enough headroom to
  attempt the 4K and 16K cases.
- [x] Document a runnable trial plan and the smallest necessary packaging
  patch, or state the blocker and the next check that would resolve it.

## Results

Preparation complete (read-only; no build, probe, model load, or service
change on the host).

### 1. Source, target, model pinned

- Source: fork branch `mi50` at `d9b4e0486b97a1bd56902c339c18f33eca70fcef`
  (2026-12-03, clean tree) in the HomeLab build checkout. The running image
  `strata-mi50:0.2.24-d9b4e0486` carries matching OCI revision labels, so
  the binary provenance is verified.
- Two-card target exists: `engine/src/split/CMakeLists.txt:116-121` builds
  one `strata-split-${N}` executable per value of `STRATA_SPLIT_CARDS`
  (2, 3 or 4; `FNX_NCARD` is compiled in), and the CMake default is
  `STRATA_SPLIT_CARDS=2` (`engine/src/split/CMakeLists.txt:17: "3 and 4
  cards have not been run with the host exchange"`). The HIP split build is
  gated on `-DSTRATA_ENABLE_HIP=ON -DSTRATA_BUILD_SPLIT=ON`; gfx906 is not
  in `AUTO_SPLIT_AMD_ARCHS` (only gfx1201 is automatic), so the build must
  name gfx906 (`CMAKE_HIP_ARCHITECTURES` / `STRATA_SPLIT_HIP_ARCHS`), and
  the engine runs `src/selftest.cu` before it loads the model.
- Model: `Qwen3.8-Flash-Next-UD-IQ4_XS`, 3-split GGUF (11 MiB + 47 GiB +
  41 GiB = 99.4 GiB on disk; `split.tensors.count` = 1,224, read from the
  shard headers; evidence `LAB-010-gguf2.out`). Same model the live 2-card
  layer-split service runs.
- Blockers, with evidence:
  1. No split binary exists in the current image: `/opt/strata/engine` in
     the running container holds only `strata`. `deploy/mi50/Dockerfile.split`
     is hard-wired to four cards: `-DSTRATA_SPLIT_CARDS=4 --target
     strata-split-4`, and it copies only `strata-split-4`.
  2. `deploy/mi50/split-config.py` is hard-wired to four cards too:
     `cfg["exe"] = "/opt/strata/engine/strata-split-4"` (line 23), default
     4 lanes, and it rewrites the engine args to `--max-context 131072
     --spec 2 --lookup 15 --conversation-cache-mib 4096 --batch 4` plus env
     `FNX_ARENA=0 FNX_EXPERT_RAM_GIB=off FNX_PF_RCCL=0 FNX_RING_GRID=32
     FNX_PRECAP=0` (each measured on the 4-card deployment,
     docs/SPLIT_ENGINE.md).
  3. Two-MI50 split is unproven hardware: the docs prove 4x MI50
     (UD-Q5_K_XL) and NVIDIA 2-card; the `k_hc` round work does not shrink
     with fewer cards (25 ms window budget), so 2-card decode may lose to
     the layer split — that is exactly what the trial measures.
  4. All routed experts must fit in card memory, minus the 700 MiB reserve
     (docs/SPLIT_ENGINE.md). This is the open fit question at two cards —
     see the estimate below.
- Smallest packaging patch: rebuild the split layer of `Dockerfile.split`
  with `-DSTRATA_SPLIT_CARDS=2 --target strata-split-2` over
  `BASE=strata-mi50:0.2.24-d9b4e0486`, and parameterize the exe name and
  lane default in `split-config.py` (one variable each). Keep the measured
  gfx906 env set (`FNX_PF_RCCL=0`: RCCL failed the warm-up on this card).
  `run-split.sh` guards its known four-card container names. Its two-card
  HomeLab caller also needs to check `strata-new` and GPU ownership.

### 2. Historical resource estimate (superseded)

Verified inputs:

- Cards: 2x MI50 32 GiB (34,342,961,152 B each). The live service currently
  holds 31.46 GiB + 31.34 GiB (rocm-smi, bytes verbatim in
  `LAB-010-strata-new-log.txt`): the layer split already uses nearly all
  VRAM on both cards.
- Live 2-card config (same model, evidence `LAB-010-strata-new-log.txt`):
  `--layer-split --spec 4 --max-context 262144 --kv int8 --kv-resident
  32768 --resident-budget-gib 43 --vram-reserve-mib 700`; startup log:
  expert cache "10561 experts, 23.81 GiB of VRAM"; conversation cache
  15,872 MiB of host RAM.
- Host RAM: 125 GiB total, 69 GiB available at check time.
- docs/SPLIT_ENGINE.md RAM rule (measured on the 4-card UD-Q5_K_XL
  deployment): about 43 GiB (27.5 GiB embedding table + ~3 GiB buffers +
  4 GiB conversation cache + 8 GiB spare); measured 31-35 GB in use.

Estimates (the split-GGUF per-tensor type sweep did not finish in this
session and no gguf dump tool is installed; each number below is
unverified unless stated):

- Experts, all-on-card requirement: total 99.4 GiB minus the
  embedding/output and dense blocks. Assuming the embedding table is the
  dominant non-expert block (~27-33 GiB, scaled from the Q5_K_XL figure by
  IQ4_XS's 4.25 bpw), experts are roughly 55-65 GiB: 27.5-32.5 GiB per card
  plus the 700 MiB reserve, against 31.3 GiB usable per card. The exact
  expert total is the open number that decides the verdict.
- KV at int8 (the live config's cache type): per-token size was not read
  from metadata this session. Order-of-magnitude placeholder of
  100-200 B/token for this hybrid-attention model: 4K adds about
  0.4-0.8 GiB, 16K about 1.6-3.1 GiB per card (even split).
- Headroom verdict:
  - 4K: the attempt is justified if experts land at the low end; per-card
    margin is about 0-3 GiB plus KV. Tight but runnable as an experiment.
  - 16K: likely short at two cards (KV alone may exceed the margin in the
    upper range).
  - Next check that resolves both: a `strata-split-2` model dry-load in the
    operator window (it reports expert bytes before committing), or a
    one-shot expert-byte total from the container's `strata-gguf` reader.
    No host change is needed for either.
- Host RAM fits: the split needs ~43-47 GiB; 69 GiB were available.

### 3. Verified GGUF sizes and open fit check

- A read-only pass with the repository's `GGUFReader` verified all three
  shards and all 1,224 tensor entries. The files total 93,682,584,224 B
  (87.25 GiB). The 144 routed-expert weights from all 48 layers total
  59,519,795,200 B (55.43 GiB). Equal raw sharding gives 29,759,897,600 B
  (27.72 GiB) per GPU. On-disk weight bytes are a lower-bound input for
  device allocations, which may have layout overhead.
- Token embeddings account for 29,475,568,640 B (27.45 GiB), and the
  other tensors for 4,676,195,840 B (4.36 GiB) across the model. The split
  can replicate some allocations, so half of those file bytes is not a
  VRAM estimate.
- The KV paragraph above mixed bytes with larger units and its capacity
  conclusion is superseded. The engine's actual KV layout, dense tensors,
  reserve, and scratch buffers still determine 4K/16K fit. Read the
  allocations during the later isolated split-engine load.
- Prepare the image and HomeLab launcher guard under LAB-011 before
  attempting the procedures below.

### 4. Follow-up procedures (after LAB-011)

Procedure A — HIP peer self-test (both directions):

1. Operator window: stop the serving containers (coordinator approval),
   both cards free.
2. Start the 2-card split build with `FNX_PEER=1`
   (`STRATA_EXTRA_ENV="-e FNX_PEER=1" deploy/mi50/run-split.sh`).
3. At start the engine probes every directed pair
   (`engine/src/split/src/engine.cu:120-133`, `hip/peer.h`): kernel stores
   into the peer's memory, a full read-back compare on both sides
   (`k_fill`/`k_cmp`, zero mismatching words), and a flag round trip
   (`k_ping`, bounded 1 s wait). With two cards this covers both
   directions.
4. Confirm in the startup log: a `fnx: peer push:` line naming the pushed
   parts (`engine.cu:133`), or the single fallback line naming the failed
   probe — any failure keeps the host exchange for the whole run.
   Reference numbers on MI50-class cards: peer stores 12-28 GB/s with no
   wrong word, peer reads 4-7.5 GB/s (push-only by design), flag round trip
   3.4 us vs 3.8 us pinned-host (docs/SPLIT_ENGINE.md, peer.h).

Procedure B — P2P vs host exchange, same binary:

1. Same image, same config, same model; the only change is the env var, per
   `hip/peer_policy.hpp`: `FNX_PEER=1` (peer push, probe-gated) vs
   `FNX_PEER=0` (host exchange, no probe, silent). Fully reversible: one
   env var, no rebuild; a failed probe also degrades safely to the host
   exchange for the run.
2. Controls: `FNX_PEER_PARTS=3` (default: window sums and attention merge),
   `FNX_PF_RCCL=0`, `FNX_PRECAP=0`, `FNX_RING_GRID=32`, the split-config
   args unchanged, MTP drafting, identical lane count in both arms.
3. Warm-up one full workload pass, then 3 runs per arm, alternating order.
   Report decode tok/s from real generation, TTFT from the server, real
   prefill with the prompt cache cold (`cached_tokens: 0`), and the
   expert-cache hit rate from the engine log stated per run. Record
   per-card VRAM (rocm-smi) and host RAM. One greedy response hash and one
   tool call per arm as the correctness check.
4. The winner goes to a third arm against the current layer-split service
   (live config above) under the same practical workload and metrics. Keep
   decode, real prefill, and effective prefill distinct per the repository
   rules.

## Task log

- 2026-12-06: opened for the Hermes worker to prepare the two-MI50 P2P trial.
- 2026-12-06T15:38Z: claimed by worker `hermes@homelab`, queue revision
  `1459cbd`. Read-only preflight: both MI50 cards are visible and responding
  (rocm-smi in the service container); VRAM on both is held by the running
  Strata service, so any GPU probe still needs its operator window.
  Preparation here is read-only and proceeds.
- 2026-12-06T15:49Z: result recorded above; moved to `done`. No host state
  was changed: no build, probe, model load, or container edit. Local
  evidence (HomeLab operator directory, filenames only):
  `LAB-010-gguf2.out` (split-GGUF shard headers) and
  `LAB-010-strata-new-log.txt` (running-service startup and settings
  lines). The per-tensor quant-type sweep over shards 2 and 3 did not
  complete; the expert total stays an estimate, flagged for the
  operator-window dry-load.

- 2026-12-06: coordinator verified the GGUF metadata and corrected the
  size and launcher assumptions. LAB-011 prepares the separate image.
