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

- [x] Record both effective configurations and their raw timings.
- [x] Report median and range for decode and TTFT by prompt length, real
  prefill and available draft acceptance counts.
- [x] Record the tool-call result for both modes and any confounders.
- [x] Verify the restored MTP-on service after the experiment.

## Results

### Protocol and recovery

- Compared Strata engine 0.1.72 from the LAB-009 image and the same
  UD-IQ4_XS model, with the same 4K and 16K request bodies, seeds and
  128-token cap in both modes. Each series had a warm-up. All six timed
  samples in each condition reported zero cached tokens.
- The first MTP-off attempt removed `--spec` and failed the native IQ
  pack's `--spec >= 2` launch guard. Restored the original config, then
  retried with the original `--spec 4`, prompt lookup, layer split and
  other launch inputs. Only the MTP layer was removed in the off
  config. Metrics confirmed `drafting=mtp` versus `drafting=off`.
  Effective `spec=6` and `prefill_cap=8192` were the same. Automatic
  expert cache sizing changed from 23,656 slots to 24,114 with MTP off.
- The first MTP-on 4K series overlapped three outside requests. A
  separate 4K rerun on MTP-on had no outside traffic, like the MTP-off
  4K series. Two MTP-off 16K samples had outside traffic. The other
  MTP-off 16K sample and all MTP-on 16K samples were clear.

### Results

Rates are tok/s and TTFT is seconds to the first streamed chunk.
Cells show median (min–max), except where the sample is named.

| Prompt and condition | Samples | Real prefill | Decode | TTFT |
| --- | ---: | ---: | ---: | ---: |
| 4K, MTP on (clean rerun) | 3 | 469.8 (469.7–470.6) | 48.1 (47.1–57.9) | 8.75 (8.73–8.75) |
| 4K, MTP off | 3 | 487.5 (487.0–488.6) | 44.4 (43.7–46.8) | 8.44 (8.42–8.45) |
| 16K, MTP on | 3 | 673.5 (673.3–674.8) | 56.7 (56.3–57.2) | 24.39 (24.32–24.39) |
| 16K, MTP off, all observed | 3 | 693.1 (688.8–697.6) | 42.9 (41.1–44.8) | 48.26 (23.55–147.79) |
| 16K, MTP off, sample without overlap | 1 | 697.6 | 41.1 | 23.55 |

- On 4K, MTP raised median decode by 8.3% and increased TTFT by
  0.32 s. MTP-on decode also led in the 16K observations. With a single
  clean MTP-off 16K sample, the size of the 16K gain and any TTFT effect
  need a quiet repeat before making a broader claim.
- Accepted/offered draft tokens on 4K were 218/489 on and 70/110 off.
  On 16K these were 241/438 on and 59/99 off. MTP-off still has prompt
  lookup, so a nonzero draft count is expected. These counters do not
  isolate drafts from the MTP source.
- Both profiles returned an API calculator tool-call payload. The
  separate SSH Hermes checks executed the terminal tool successfully in
  both modes. The original MTP-on config was restored and passed the
  health and authenticated inference checks.
- Keep MTP enabled for the current HomeLab serving workload. The
  experiment did not change the default operating profile.
- Local evidence ID `LAB-006/20261206`: `raw-a.jsonl`,
  `raw-a-recheck.jsonl`, `raw-b.jsonl`, mode and health captures,
  `hermes-tool-on.jsonl`, `hermes-tool-off.jsonl`, and
  `run-progress.log`.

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

- 2026-12-06 15:33 UTC — SSH-coordinated attempt complete. Recorded the MTP
  A/B, both Hermes tool executions, the first MTP-off launch failure
  and retry, and the verified restore. Moved to `done`.
