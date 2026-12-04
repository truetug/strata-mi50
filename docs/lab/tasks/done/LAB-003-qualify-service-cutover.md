# LAB-003 — Qualify the HomeLab service cutover

## Goal

Confirm the reviewed Strata MI50 image can serve the existing endpoint and
Hermes clients.

## Setup and scope

- The HomeLab operator owns the cutover through SSH. Use the existing cutover
  and rollback procedure.
- Use the reviewed 0.1.72 image on both MI50 cards with the existing IQ4_XS
  model. Preserve the client endpoint and authorization.
- Collect the operator's report without keys, private endpoints or raw
  configuration.

## Acceptance criteria

- [x] Verify the loaded engine revision, model and authenticated API.
- [x] Record a successful Hermes text response and a real terminal tool call.
- [x] Record which services are active and enabled and how to roll back.

## Results

Cutover completed 2026-12-04.

**Engine and image.** Engine reports `strata 0.1.72`; the image carries the
`0.2.24` version label with revision `d9b4e0486`. Source is the upstream Strata
repository; the tag `v0.2.24` describes the same engine version.

**Model.** Qwen3.8-Flash-Next (abliterated), UD-IQ4_XS, three GGUF shards read
in place from the model directory. Context 262 144 tokens, KV int8.

**Serving.** Both MI50 cards with the layer split, MTP draft active, expert
cache 99.6–99.9 % hit. Decode throughput measured on three consecutive
400-token runs: 57.1, 59.0, 55.0 tok/s. Before the layer split was enabled the
same image served 41.5 tok/s on a single card with the cache at 94.7 % — the
split is what restores both the hit rate and the speed.

**API and authorization.** The OpenAI-compatible endpoint is preserved.
Authorization was re-established with an API key: the endpoint answers 401
without a key and 200 with it. Both clients were restarted against the new
endpoint and hold the key.

**Evidence — Hermes text response.**

    Я qwen3.8-flash-next с контекстом 262 144 токенов (262K).

**Evidence — real terminal tool call.** Asked Hermes to report free space on a
local volume; it executed the command itself and answered with the figures:

    Свободно 37G (занято 84% из 229G).

**Services.** The model is served by one container with the `unless-stopped`
restart policy, published through the local reverse proxy. The previous systemd
unit is stopped and disabled; its files are retained so a rollback needs no
re-installation.

**Rollback.** The previous unit, engine wrapper and serve configuration are kept
on the operator's machine together with the previous image and its built engine.
Procedure: stop and remove the current container, re-enable and start the
previous unit, and point the reverse proxy and the client base URLs back to the
previous port.

## Task log

- 2026-12-04: image transferred and started; engine built from source inside the
  image for gfx906; model files reused in place.
- 2026-12-04: three fixes during qualification — the server bound to loopback
  only, the public name was rejected by the Host check, and the draft layer
  could not write its vocabulary into a read-only mount.
- 2026-12-04: the generated configuration used a single GPU and no layer split;
  corrected to both cards with the split, which restored the expert cache hit
  rate and raised decode from 41.5 to ~57 tok/s.
- 2026-12-04: authorization restored, both clients re-pointed, evidence recorded.
- 2026-12-04: internal names, service inventory and private paths removed from
  this card before publication.
- 2026-12-04: task closed.
