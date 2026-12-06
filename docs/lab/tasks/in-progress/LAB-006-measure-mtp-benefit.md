# LAB-006 — Measure MTP benefit on two MI50 cards

## Goal

Quantify how much the current MTP mode improves our decode workload.

## Setup and scope

- Use the live [LAB-009 profile](../done/LAB-009-measure-candidate-baseline.md)
  as the MTP-on reference. Compare it with MTP off using the same model,
  image, context settings, request bodies and generation parameters. Record
  any pipeline or residency setting that changes when MTP is disabled.
- Before a service transition confirm HomeLab is idle, save the current
  deployment inputs locally, and establish a recovery path. Run only one
  serving instance on the two GPUs. Restore the original MTP-on deployment
  when finished or on failure, and verify authenticated health and an
  inference request. Stop and record a blocker if a quiet run or safe
  recovery cannot be established.
- Give both modes the same warm-up. Measure at least three 4K and three
  16K uncached requests per mode using the LAB-009 recipe. Record per-request
  prompt tokens, cached tokens, raw timings and errors. If unrelated traffic
  overlaps a sample, record it separately. Run the same harmless Hermes tool
  check in both modes and record how execution was verified.
- Queue changes to speculative window size or a DFlash2 comparison separately.

## Acceptance criteria

- [ ] Record both effective configurations and their raw timings.
- [ ] Report median and range for decode and TTFT by prompt length, real
  prefill and available draft acceptance counts.
- [ ] Record the tool-call result for both modes and any confounders.
- [ ] Verify the restored MTP-on service after the experiment.

## Results

No results recorded.

## Task log

- Initially blocked on LAB-009 and an experiment window.
- 2026-12-06: The operator delegated execution to the Strata Hermes worker.
  LAB-009 and LAB-005 are done. Opened for a controlled run when the
  HomeLab service is idle.
- 2026-12-06 14:55 UTC — claimed (attempt 1) by Strata Lab bot (hermes,
  @tug_hermes_strata_bot) on HomeLab. Queue revision 33b72f9. Plan: MTP-on
  phase on the live service, then one controlled container restart with MTP
  off on the same image, model and request recipe (LAB-009 fixtures,
  warm-up + 3 x 4K + 3 x 16K + tool check per mode), then restore the
  original MTP-on config and container. The MTP-off variant removes
  `--mtp`/`--spec 4` and adds `--suffix-draft 0 --lookup-max-t 0` so no
  drafting remains (recorded as a configuration divergence). One host-side
  shell transaction runs both switches and the restore, because the agent
  session shares this server.
