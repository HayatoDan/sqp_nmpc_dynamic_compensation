# Summary

The software reproduces the paper's inverted-pendulum comparison between unit
gain NONE, optimized static gain OPT_STATIC and dynamic compensation OPT_DYNAMIC
(saved name OPT). The prediction is single-step RK4, N=5, delta=.025 s.
The continuous plant/SQP/compensator uses ode45; pending finite-iteration ADMM
directions are released one update later. Algorithms and scientific settings
are retained from the research package.

functions_for_simulation contains the nonlinear model, exact-Hessian QP and
raw ADMM maps; functions_for_observation contains experiments, compensator
design and monitoring; functions_for_env_validation handles data and cache
contracts. functions_for_certificate and +paper_demonstration_proof retain
optional exact-source proof functionality. Reference trajectories, matrices,
settings and paper PDFs have separate terms and provenance manifests.

Mode 1 replots the saved data. Mode 2 fixes the saved full-precision realizations,
and Mode 3 repeats the bounded AUTO design and simulation. The Phase 3 clean-clone
check passed all eight scientific figure comparisons and all Mode 2 checks.
See [Phase 3](docs/phase3_report.md) for the separate Mode 3 performance and
coefficient verdicts. The windows document observed constraint behavior.

The reference data and manuscript PDFs are provided under CC BY 4.0.
The source-code license and bundled utility attributions are documented separately.
