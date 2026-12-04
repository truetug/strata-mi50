# LAB-007 — Measure memory headroom with two clients

## Goal

Find the RAM and VRAM limits relevant to concurrent Hermes and web clients.

## Setup and scope

- Compare the LAB-009 conversation-cache budget with an explicit 8 GiB limit
  for one fixed single-client workload.
- With one selected budget, compare one and two clients at a short and a
  longer prompt length. Record the serving slot count so queued and parallel
  work remain distinct.
- Use an assigned trial window. Observe per-card VRAM, RAM, swap, queueing,
  response times and failures.

## Acceptance criteria

- [ ] Report the cache-limit comparison and the one/two-client results with
  the observed scheduling.
- [ ] Identify memory pressure, failures and the longest tested prompt.
- [ ] Provide reproducible request and evidence references.

## Results

No results recorded.

## Task log

Blocked on LAB-009 and an approved load-test window.
