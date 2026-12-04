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

Record the engine version and executable identity, build source commit,
ROCm version, hardware and GPU count, model revision and quantization,
workload, cache state, and MTP setting. Record the queue revision separately
in the task log. If the build used local changes, identify the patch or its
digest. If the source tree cannot be tied to the running binary, mark the
build provenance unverified. For a sharded model, identify the manifest
or record the revision and the hashes of the files used for the run.

Label launch settings and effective engine settings with their sources.
Name the tool and units for hardware measurements. For PCIe, record the
negotiated link. For VRAM, use the same units for capacity and usage.

Keep decode, real prefill, and effective prefill rates distinct as described
in the repository rules. Use the existing `docs/gfx906-results/` and
`docs/bench-results/` locations when evidence belongs in Git. Keep raw
captures verbatim at the source. List only the evidence ID and filenames
for captures that stay on HomeLab.

The first milestone is a repeatable baseline for the installed HomeLab setup.
Use the inventory to pin the build and model before comparing benchmark runs.
