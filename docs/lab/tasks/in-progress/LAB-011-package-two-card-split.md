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

- [ ] A separate image builds and contains the executable `strata-split-2`.
- [ ] Config checks cover the legacy four-card path and the two-card
  HomeLab-style MTP directory, engine selection and distinct trial config.
- [ ] The launcher rejects an active `strata-new` and GPU occupancy. The
  working service remains healthy, and a later GPU trial requires its
  own operator window.
- [ ] The code commit and the image identity or concrete build blocker are
  recorded and published.

## Results

No results recorded.

## Task log

- 2026-12-06: opened for the Hermes worker. LAB-010 preparation is done.
  The source-based metadata totals are recorded in LAB-010.
- 2026-12-06T16:44Z: claimed by worker `hermes@homelab`, queue revision
  `3c6ee95`. Source worktree `~/strata-lab-worktrees/lab-011` on branch
  `tug/lab-011_split-2-image`, started from the pinned mi50 revision
  `d9b4e0486`.
