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

- [ ] Produce a reference manifest with sources for artifact identities and a
  list of unresolved fields.
- [ ] Identify all four LAB-002 request fixtures and how to reproduce the
  actual requests.
- [ ] State the known stock and candidate configuration differences, including
  cache and startup conditions.

## Results

No results recorded.

## Task log

Ready for the HomeLab agent. This card does not require the candidate to be
running.

### 2026-12-04 18:39 UTC — claimed (attempt 1)

- Worker: Strata Lab bot (hermes, @tug_hermes_strata_bot) on HomeLab.
- Queue revision: 51b9985 (branch `tug/strata-lab`).
- Status moved to `in-progress`. Read-only inventory only; heavy full-shard
  hashing evaluated separately per the card.
