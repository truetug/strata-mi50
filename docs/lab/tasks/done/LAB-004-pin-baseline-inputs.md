# LAB-004 — Pin HomeLab baseline inputs

## Goal

Prepare the reference manifest for the first 0.1.72 baseline. This inventory
can run while the service is unavailable.

## Setup and scope

- Start from LAB-001 and LAB-002. Inventory the reviewed image and binary
  checksum, model and tokenizer, GGUF shards, expert pack, MTP artifacts and
  LAB-002 fixtures.
- Use existing manifests and saved evidence. Distinguish intended flags from
  observed settings. Record missing identifiers and what would verify them.
- Use read-only local inspection. Preserve services, GPU workloads and caches.
  Record full-shard hashing or other heavy I/O as a separate follow-up if it
  is needed.

## Acceptance criteria

- [x] Produce a reference manifest with sources for artifact identities and a
  list of unresolved fields.
- [x] Identify all four LAB-002 request fixtures and how to reproduce the
  actual requests.
- [x] State the known stock and candidate configuration differences, including
  cache and startup conditions.

## Results

### Reference manifest (sources; full hashes in evidence)

Candidate (reviewed) image:
- `strata-mi50:0.2.24-d9b4e0486`, image ID `8d422f099b7a`, created
  2026-12-04T12:52Z. OCI labels: version `0.2.24`, revision
  `d9b4e0486b97a1bd56902c339c18f33eca70fcef` (source).
- Engine binary `/opt/strata/engine/strata` (identical copy under
  `terminal/engine/`): reports `strata 0.1.72`,
  SHA-256 `da17c77b3070b321…b8556b3`. Vendored ggml sits at the fork's
  llama.cpp pin `3cf03257` (matches the repository pin `3cf03257f219`).
- In-image HIP `7.15.26333` (stock container runs HIP `7.14.60850`).
  Base ROCm image tag is not in the image labels (Dockerfile chain starts
  from `strata-gfx906:0.2.12-mi50-vision`); confirm at the LAB-003
  cutover.
- Startup: entry `strata-entry.sh` links configs from the data volume
  (`config/strata-*.json`), runs `terminal/setup.py` with `SETUP_ARGS`,
  `START_ARGS`, `PORT` from the environment. Those values are not baked
  into the image.

Stock running build (from LAB-001/LAB-002, re-verified):
- Engine `build-906/strata` SHA-256 `edf6c401…af7884` (27,980,488 B),
  version 0.1.69, source `niko1221/strata @ b28ca95e3e68` (tag `v0.2.22`)
  plus the local `strata_hip.h` patch (SHA-256 `e81dd57e…`).
- Runtime container `strata-gfx906-builder:20261020`
  (`8ee1e5688332`), ROCm 7.14 gfx906. Vision helper `strata-vision`
  SHA-256 `692c84b9…b9d512`.

Model and artifacts (model volume; sizes pin identity where hashes are
deferred):
- GGUF `Qwen3.8-Flash-Next-UD-IQ4_XS-0000N-of-00003.gguf`, sizes
  10,946,624 / 49,835,229,856 / 43,836,407,744 bytes. Shard-1 GGUF v3
  header: `general.name=Qwen3.8 Flash Next`,
  `general.architecture=qwen4exp`; KV metadata spills into shard 2
  (split format). Full-shard SHA-256 (~93.7 GB) is a recorded heavy-IO
  follow-up.
- Expert pack `pack-iq4xs` (1.4 GB) with `index.txt`,
  `native_experts.txt`, `conversions.json`, `compat-bf16.json`; tokenizer
  `chat_template.jinja` SHA-256 `12827f24…`, `tokenizer.json`
  `1b2c88fa…`.
- MTP runtime `mtp/rt`: `dense.bin` `c724dc0b…`, `experts.bin`
  `09398406…`, `dense.txt` `991456cf…`. `expert-profile.bin`
  `8f59b4aa…` (196,632 B). Vision mmproj BF16 `b1a82259…` (907,543,008 B).

LAB-002 fixtures:
- `warmup.json` `d3365c57…`, `performance-prompt-4k-r1` `bda0e60c…`,
  `r2` `e898eec0…`, `r3` `6d3b3300…` — identical to the corpus
  `MANIFEST.sha256`. Reproduce by posting only
  `model` + fixture `messages` + `seed` + `max_tokens: 128` +
  `stream` with `include_usage` to `/v1/chat/completions`; the exact
  bodies are saved in the LAB-002 evidence (`raw-stream.jsonl`,
  `run_baseline.py`).

### Intended flags versus observed settings

- Intended (service config, stock): `--serve --pack pack-iq4xs`,
  `--native` IQ4_XS shards, `--mmap-experts`, `--expert-profile`,
  `--expert-cache auto`, `--layer-split 24`, `--prefill 1024`,
  `--spec 4`, `--max-context 262144`, `--kv int8`,
  `--pipeline-windows 2`, `--mtp mtp/rt`, `--spec-min-p 0.5`.
- Observed (engine metrics): all of the above hold, except the engine
  reports `spec 6` (`mtp_max 4`, `lookup 3`) for the passed `--spec 4`;
  `expert-cache auto` resolved to 22803/24576 resident slots (51.6 GiB);
  prefill 2 stages, `pcie_frac 0.15`, conversation cache 8 GiB / 4 slots.
- Candidate intent (LAB-003/LAB-009): same IQ4_XS + MTP profile on both
  MI50 cards; the concrete `SETUP_ARGS`/`START_ARGS` and generated config
  JSON are not pinned in the image and must be captured at cutover.

### Known stock versus candidate configuration differences

- Engine 0.1.69 (upstream checkout `b28ca95e`, local hip_compat patch)
  versus 0.1.72 (`d9b4e0486b97`, patched tree vendored into the fork).
- HIP 7.14 (stock container) versus HIP 7.15 (candidate image).
- Startup path: stock starts the engine directly under the Python
  server with an explicit flag list; the candidate starts through
  `setup.py` with volume-backed configs (a first run executes a setup
  pass; configs survive container recreation).
- Cache conditions: the LAB-002 baseline was cache-cold per prompt (all
  `cached_tokens = 0`); the candidate run must match that state or
  record its own reuse explicitly.

### Unresolved fields

- Hugging Face revision and per-shard GGUF SHA-256 (no HF metadata files
  beside the shards; verify by a full-shard hashing follow-up, ~93.7 GB
  read).
- Host amdgpu driver version (kernel-built-in, no version string).
- Candidate `SETUP_ARGS`/`START_ARGS`, generated config JSON, and base
  ROCm image tag (capture during the LAB-003 cutover).

Evidence ID `LAB-004/20261204` (operator-local): `manifest.txt` (full
SHA-256 values), `candidate-inspect.txt`, `gguf_header.py`,
`gguf-header.txt`.

## Task log

Ready for the HomeLab agent. This card does not require the candidate to be
running.

### 2026-12-04 18:39 UTC — claimed (attempt 1)

- Worker: Strata Lab bot (hermes, @tug_hermes_strata_bot) on HomeLab.
- Queue revision: 51b9985 (branch `tug/strata-lab`).
- Status moved to `in-progress`. Read-only inventory only; heavy full-shard
  hashing evaluated separately per the card.

### 2026-12-04 18:50 UTC — result recorded (attempt 1)

- Reference manifest written from read-only inspection (host files, docker
  inspect, one device-free `sha256sum` run inside the candidate image,
  GGUF header parse). Services and workloads untouched.
- Full-shard GGUF hashing (~93.7 GB) recorded as a follow-up, not run.
- Status moved to `done`. Evidence ID `LAB-004/20261204` (operator-local).
