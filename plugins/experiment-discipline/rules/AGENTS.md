# Global Research & Experiment Discipline (Always-On Rules)

When designing, debugging, or running ML/robotics/simulation experiments, training jobs, or batch evaluations, follow these hard rules:

1. **Performance & Hardware Check First**:
   - Never default to CPU software rendering (e.g., `MUJOCO_GL=osmesa`) on GPU machines; verify hardware rendering (`glx` / `egl`) first.
   - Never repeatedly cold-load large models inside subprocess loops when a single process can iterate over arms/states.
   - Benchmark 1 minimal unit first; if per-step/per-trial latency is abnormally slow, stop immediately and profile the bottleneck instead of waiting.

2. **Mandatory Pre-Flight Resource & Cost Estimation**:
   - Before launching any high-cost task (expected wall time > 10 min, multi-GPU run, paid LLM/API token calls, multi-checkpoint training, or > 5 GB disk output), **stop and present a measured estimate** of: **Wall Time & GPU-hours**, **GPU count & peak VRAM** (checked against `nvidia-smi`), **LLM/API Tokens & cost**, **Disk delta** (checked against `df -h`), and **Stop-loss threshold**. Wait for user confirmation when cost/resource impact is significant.

3. **Minimal Causal Isolation on Failure (No Blind Tuning)**:
   - On training/eval collapse (e.g., 0% SR), never blindly change datasets, learning rates, or steps, and never overwrite multiple components in the same directory.
   - Run tensor/I/O parity checks, 0-step/1-step base-equivalence checks, and isolated control experiments (e.g., 2×2 in separate directories) first.

4. **Gate-Driven Scaling (No Premature Large Matrices)**:
   - Follow **Stage 0 (smoke + timing) → Stage 1 (small decision gate with explicit pass/stop criteria) → Stage 2 (full locked-protocol run)**. Never launch full sweeps before Stage 1 passes.

5. **Keep Hot Paths Lean**:
   - Never put heavy synchronous calls (CLI agent subprocesses, unbounded escalation probes, unnecessary point-cloud/video overhead) inside online simulation/inference loops. Always evaluate both performance gain and latency/token overhead.

6. **Hypothesis-First & Honest Protocol**:
   - Tie every experiment to a falsifiable hypothesis and target table before writing scripts; finish the core closed loop before building side features.
   - Lock seeds, retry budgets, checkpoints, and configs across compared arms; invalidate mismatched runs immediately and separate exploratory runs from final results.

> When planning an experiment, estimating run cost, or diagnosing a training/evaluation regression, load the `experiment-discipline` skill for the full estimation template and checklists.
