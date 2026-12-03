---
name: experiment-discipline
description: >-
  Operational runbook for designing, estimating, running, and debugging ML, VLA,
  or robotics simulation experiments. Use whenever launching batch evaluations,
  model training/fine-tuning, multi-GPU sweeps, paid LLM/API evaluation loops,
  or diagnosing sudden performance regressions and slow runs.
---

# Research Experiment Discipline — Execution SOP

Follow this procedure before running costly experiments or when debugging abnormal speed/performance.

## 1. Pre-Flight Hardware & Throughput Check (1–2 min)

Before running any batch evaluation, simulation rollout, or training job:

1. **Check live resources**:
   - Run `nvidia-smi` to verify GPU count, free VRAM, and existing jobs.
   - Run `df -h` on output/checkpoint/dataset mount points.
2. **Check rendering & execution path** (for MuJoCo / LIBERO / Gym / simulator workloads):
   - Confirm GPU hardware rendering (`MUJOCO_GL=glx` or `egl`) works; **never** leave `MUJOCO_GL=osmesa` hardcoded on a GPU host.
   - Confirm large models (VLA/LLM/VLM) are loaded **once per worker** rather than reloaded per state/arm via nested `subprocess` calls.
   - Confirm online hot paths have **zero** heavy synchronous calls (no synchronous headless CLI agent calls, no unbounded retry/escalation probes, no unnecessary per-step pointcloud extraction or video encoding).
3. **Measure 1 unit first (Stage 0 smoke)**:
   - Run 1 minimal unit (e.g., 1 task × 1–3 trials, 1 state, or 10 training steps) to measure actual:
     - `seconds / unit` (and `seconds / step`),
     - peak GPU VRAM per worker,
     - exact token count per API call (if any),
     - disk bytes written per unit.
   - **Sanity check**: If latency is 2×+ slower than expected for the hardware, **halt and profile** before scaling.

## 2. Mandatory Resource & Cost Estimation Gate

Trigger this gate before ANY task meeting one or more criteria:
- Estimated wall time **> 10 minutes**
- Uses **multiple GPUs** or > 50% of a GPU's VRAM
- Incurs **LLM / API token billing**
- Saves **multiple checkpoints** or **> 5 GB** of trajectories/videos/datasets

Present this table (grounded in Stage 0 measurements, never guesses) before starting the full run:

| Dimension | Estimate | Basis / Live Check |
| :--- | :--- | :--- |
| **Wall Time & Compute** | `~X min` wall (`~Y GPU-h`) | `measured_s_per_unit × N_units ÷ K_gpus` |
| **GPU & Peak VRAM** | `K` GPUs, `~M GB / GPU` | Model + activations/grad + sim buffer vs. `nvidia-smi` free |
| **Tokens & API Cost** | `T` tokens (`~$C`) / `0 tokens` | `calls × avg_in_out_tokens` (specify model & pricing) |
| **Disk Output** | `~D GB` | Checkpoints / HDF5 / videos vs. `df -h` free |
| **Stop-Loss Condition** | Abort if ... | e.g., > 2× expected latency, OOM risk, or early gate < threshold |

If the run is expensive (long wall time, high VRAM contention, notable API spend, or large disk footprint), **wait for explicit user confirmation** before launching.

## 3. Gate-Driven Experiment Progression

Never jump straight to a full benchmark sweep or large state matrix:

1. **Stage 0 — Smoke & Benchmark**:
   - Minimal run (1 task × 3–5 trials or 1–2 states) to verify zero crashes, correct logging fields, locked protocol args, and real unit timing.
2. **Stage 1 — Decision Gate**:
   - Smallest representative comparison (e.g., 1 hard task × 5–10 trials, or small held-out subset) with **pre-declared pass and reject criteria** covering both primary metric and cost overhead.
   - If Stage 1 fails or overhead outweighs gain, **stop and reject**; do not expand to full suite.
3. **Stage 2 — Locked Full Run**:
   - Freeze and verify identical across all arms: checkpoint hash/path, random seeds, retry budget, config files, and evaluation script.
   - Present the Section 2 estimation table, then execute across available GPUs.

## 4. Minimal Causal Isolation for Training / Eval Collapse

When a fine-tuned checkpoint or code change unexpectedly degrades (especially dropping to 0% or collapsing on held-out tasks):

1. **Stop tuning blindly**: Do NOT swap datasets, lower LR, or increase steps before isolating the bug.
2. **Run a 0-step / 1-step equivalence check**:
   - Evaluate a 0-step or 1-step checkpoint saved through the exact training pipeline.
   - If it already collapses relative to the base model, the bug is in **component initialization, checkpoint save/load, tokenizer/stats overwrite, or inference wrapper** — NOT data volume or hyperparameters.
3. **Check I/O & tensor parity**:
   - On an identical observation, compare training-time vs. inference-time image orientation/resolution, proprio/state frame (relative vs. absolute), normalization stats, action chunking, and gripper sign/range.
4. **Isolate variables in separate directories (2×2 matrix)**:
   - Test suspect factors (e.g., `init_components_from_base` × `base_stats`) in **independent output directories**. Never patch multiple files sequentially in one directory and attribute recovery to the last edit.

## 5. Hypothesis & Protocol Checklist

Before authoring a new feature or experiment script, verify:
- [ ] Which falsifiable hypothesis (`H1 / H2 / ...`) and paper table does this serve?
- [ ] Are confounders controlled (e.g., `NONE_RETRY` for extra-attempt confounders, matched `Normal-FT` for extra-training confounders, fixed checkpoint for table-maintenance ablations)?
- [ ] Is the core closed loop already working? (Do not spend days on peripheral modules while the core pipeline is broken.)
- [ ] Are exploratory runs kept separate from final locked-protocol results?
