# LAB-011 — Package the two-card MI50 split image

## Goal

Build a separate gfx906 image with `strata-split-2` and prepare a safe
launch for the later HomeLab P2P trial.

## Setup and scope

- Base source `d9b4e0486b97a1bd56902c339c18f33eca70fcef` and base image
  `strata-mi50:0.2.24-d9b4e0486`. Work in the separate
  `tug/lab-011_split-2-image` worktree. Keep the queue on `tug/strata-lab`.
- Packaging: use the existing split Dockerfile and scripts. Make the
  compiled card count explicit, preserve the four-card defaults, and
  select the matching engine in the generated config. The two-card trial
  defaults to one request lane and an 8192-token context. Keep it separate
  from the serving config and bind its trial port to loopback.
- Model interface: preserve the pinned native model and MTP settings.
  HomeLab uses `--mtp DIR` and has `DIR/draft_vocab.bin` without an
  explicit `--mtp-draft-vocab`. Support both forms. The weights may be
  mounted separately at `/models`; preserve a read-only model mount for
  the two-card trial. Check the exact expert size in LAB-010.
- Runtime safety: the two-card launch must fail while `strata-new` or
  another serving container is running, or if any host KFD process holds
  the GPUs. Fail closed if occupancy cannot be checked and keep the live
  config intact. Use a distinct test container and config. Do not remove
  any existing trial container automatically in two-card mode.
- Build with a small parallel job count (at most four jobs) and check the
  host resources first. Use a distinct local image tag that includes
  `split-2`. Validate the resulting image and config with no GPU devices
  mounted. No model load, P2P probe, service stop, port change or driver
  change in LAB-011.
- Use existing tests and targeted shell/config smoke checks. Keep logs,
  model data, secrets and machine-specific settings out of Git. Push the
  reviewed implementation to the code branch only. Record the code
  commit, image ID, checks, and any pending runtime blocker in this card.

## Acceptance criteria

- [x] A separate image builds and contains the executable `strata-split-2`.
- [x] Config checks cover the legacy four-card path and the two-card
  HomeLab-style MTP directory, engine selection and distinct trial config.
- [x] The launcher rejects an active `strata-new` and GPU occupancy. The
  working service remains healthy, and a later GPU trial requires its
  own operator window.
- [x] The code commit and the image identity or concrete build blocker are
  recorded and published.

## Results

- Image: `strata-mi50-split-2:0.2.24-lab011`, ID `fefd1cf2f021`, built from
  code branch `tug/lab-011_split-2-image` at commit `ad97426e5` over
  `strata-mi50:0.2.24-d9b4e0486` with `CARDS=2 BUILD_JOBS=4` (4 concurrent
  jobs, docker default runtime `runc`, no GPU devices attached).
- Engine: `/opt/strata/engine/strata-split-2` present and executable inside
  the image (45 MB); the image carries `STRATA_SPLIT_CARDS=2`, which the entry
  script turns into the `split-2.json` default config name and the
  `strata-split-2` engine selection. Card count and lanes are separate
  (`SPLIT_LANES` overrides lanes only). Two-card defaults: 1 lane, 8192
  tokens, `--mtp DIR` with `DIR/draft_vocab.bin` accepted in place of
  `--mtp-draft-vocab`, distinct log `strata-split-2.log`, loopback trial port
  `127.0.0.1:8096`, read-only `/models` mount.
- Two gfx906 compile fixes were needed on the branch: `dflash2.cu` took the
  RDNA-only `permlanex16` builtin (fixed with the sibling `s26_tsum.cuh`
  guard), and the RDNA-only GR/MMVQ/GDN branches were excluded (my source
  guards plus the coordinator's equivalent `strata_gpu_engine.cmake` switch
  and the `docs/GFX906.md` note, merged as `8c1c883bd`).
- Validation (no GPU, no model load, service never stopped): 16 host-side
  config checks covering the four-card defaults and the two-card HomeLab-style
  MTP directory; 6 launcher guard checks (rejects live `strata-new`, rejects
  KFD PID occupancy, fails closed on unreadable KFD dir, never removes an
  existing trial container); in-image config generation from a HomeLab-style
  fixture produced `strata-split-2`, 8192, 1 lane, `/data/mtp/rt/draft_vocab.bin`.
- Working service: `strata-new` untouched and responding (HTTP 401 on an
  unauthenticated request) after all checks. A GPU trial and the P2P probe
  still need their own operator window (LAB-010 fit estimate stands).
- Acceptance checklist:
  - [x] A separate image builds and contains the executable `strata-split-2`.
  - [x] Config checks cover the legacy four-card path and the two-card
    HomeLab-style MTP directory, engine selection and distinct trial config.
  - [x] The launcher rejects an active `strata-new` and GPU occupancy. The
    working service remains healthy, and a later GPU trial requires its own
    operator window.
  - [x] The code commit and the image identity or concrete build blocker are
    recorded and published.
- Limits: no GPU run of `strata-split-2` was performed (operator window); the
  four-card image rebuild with the new Dockerfile defaults was not exercised
  (defaults preserve the old compile target; only `-j` caps at 4).

## Task log

- 2026-12-06: opened for the Hermes worker. LAB-010 preparation is done.
  The source-based metadata totals are recorded in LAB-010.
- 2026-12-06T16:44Z: claimed by worker `hermes@homelab`, queue revision
  `3c6ee95`. Source worktree `~/strata-lab-worktrees/lab-011` on branch
  `tug/lab-011_split-2-image`, started from the pinned mi50 revision
  `d9b4e0486`.
- 2026-12-06T17:25Z: result recorded above; moved to `done`. Code branch
  `tug/lab-011_split-2-image` published through `ad97426e5` (packaging
  `b8f04f242`, gfx906 compile fixes `c20cf8acf` and `ad97426e5`; the
  coordinator's equivalent cmake switch and `docs/GFX906.md` note landed as
  `8c1c883bd` during the work and were kept). Image
  `strata-mi50-split-2:0.2.24-lab011` ID `fefd1cf2f021`, built from
  `ad97426e5` (clean tree), `CARDS=2 BUILD_JOBS=4`, no GPU devices. Local
  evidence (worker scratch directory, filenames only): `lab011-build.log`,
  `lab011-build2.log`, `lab011-build3.log`, `lab011-build4.log` (raw build
  output; 1-2 show the pre-fix `permlanex16` failures), `guard-checks.sh`
  and `cfgcheck.py` (the guard and config check scripts),
  `image-checks.sh` (image validation). No service, config, port or driver
  change; no GPU probe run (next: operator-window dry-load per LAB-010).
