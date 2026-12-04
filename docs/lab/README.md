# Strata HomeLab

Use this guide to organize inference work on the HomeLab MI50 machine. Keep each
assignment and its results in one Markdown file.

## Start here

1. Read the [repository rules](../../AGENTS.md) and the access instructions for
   the machine named in the assignment. The T5810 access record applies to
   T5810. Use the operator's HomeLab instructions for other machines.
2. Follow the [task queue workflow](TASKS.md). Use the
   [task template](TASK_TEMPLATE.md) to create a new assignment.
3. For inference work, use the [gfx906 guide](../GFX906.md) and the
   [community benchmark guide](../COMMUNITY_BENCHMARKS.md). Use the
   [standard benchmark protocol](../BENCHMARK_PROTOCOL.md) when the task calls
   for that workload.

## Measurements

Record the source commit, engine and ROCm versions, hardware and GPU count,
model revision and quantization, workload, cache state, and MTP setting. Keep
decode, real prefill, and effective prefill rates distinct as described in the
repository rules. Link the evidence from the task. Use the existing
`docs/gfx906-results/` and `docs/bench-results/` locations as applicable.
Keep raw evidence verbatim where it was captured. Review it before sharing and
link to a local copy if it contains private data or is too large for Git.

The first milestone is a repeatable baseline for the installed HomeLab setup.
The queue starts with an inventory to document that setup before a benchmark
task specifies the model, workload, and run conditions.
