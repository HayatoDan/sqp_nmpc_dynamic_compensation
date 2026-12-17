# Phase 3 numerical reproduction protocol

This protocol is fixed before execution. Use MATLAB R2024b Update 7 on Windows,
the saved five-second settings, the published three case identities, and the
independent candidate checkout. Use fresh ignored output directories. Mode 2
uses the exact four saved dynamic coefficients and the exact saved static gains.
Mode 3 uses the saved AUTO configuration. Set certificate mode to OFF in both.

For numerical vectors, apply the elementwise criterion
`abs(actual-reference) <= atol + rtol*abs(reference)`. Require all applicable
checks below to pass for a Mode 2 result. Keep the original and reproduced
values, maximum absolute discrepancies, and failed checks in JSON.

| Item | Criterion |
| --- | --- |
| Configuration and initialization | Exact saved case specs and Mode 2 coefficients. Compare the initial plant, primal-dual, warm, held and compensator states at absolute 1e-10. Compare initial torque at absolute 1e-10 N m. |
| Time range and physical trajectories | Every case completes 200 intervals over [0,5] s. The 201 controller times and 801 common observation times match within 1e-12 s. For theta (rad), omega (rad/s) and torque (N m) compare both fixed grids at atol 1e-7 in the corresponding units and rtol 1e-5. |
| Direction delay | At all 200 steps the sample and release clocks correspond to consecutive controller times within 1e-12 s. Pending direction and terminal warm state must match the next held direction and warm state exactly. The first held direction is zero. Independently check the analytic p and chi update over each interval using the old held direction at atol 1e-9 and rtol 1e-8. |
| Constraints and events | Compare minima of the physical constraint margins over common and ODE-accepted observations at atol 1e-7 and rtol 1e-5. Compare event identities by type, quantity, episode and entry/exit with exact counts. Compare detected times within one maximum ODE step (0.00625 s). Require NONE to exceed all three limits and both compensated cases to remain inside at observed points without physical limit events. |
| Spectrum and frequency | Spectrum status and classification agree. Physical lifted matrix and radius agree at absolute 1e-8. Compare oscillatory angle-derived frequency, modal rate, compensator pole/zero/DC/direct gain and the saved 500-point gain and phase response at atol 1e-7 and rtol 1e-7 in their respective units. |
| Decay and paper claims | Rebuild the norm of the physical augmented state on the 201 controller times. Compare at atol 1e-7 and rtol 1e-4. Compare the least-squares slope of log distance on the fixed interval [2,5] s at absolute 1e-4 per second. Require negative slopes in both compensated cases, faster empirical decay for the dynamic case, NONE final distance at least its initial distance, and the paper's radius values to the printed six decimal places. |

Mode 3 has separate verdicts for coefficients and design performance. Report
bit equality as a separate fact. The coefficient tolerance is absolute 1e-7
and relative 1e-7 on each stored realization coefficient, and on the saved
dynamic DC design parameter. The performance tolerance is absolute 1e-6 on
each recomputed one-period spectral radius. Require the published stability
ordering, five-second completion, observed constraint outcomes and qualitative
decay results above. A different realization can meet performance criteria.
Compare the design budgets and preserve the complete search records. Full
trajectory equivalence is assessed independently in Mode 2.

Resource limits per run are 180 s wall time, 4 GiB aggregate private memory
for the dedicated MATLAB process tree, and 256 MiB per run of generated files.
The supervisor polls once per second and terminates the process tree on a limit.
Use existing single-thread runtime and serial AUTO evaluation. The saved search
budgets are 1,000 static and 6,000 dynamic evaluations. Allow one attempt per
mode, apart from a launch failure that occurs before MATLAB starts the experiment.
Proof processing has a zero run budget for this reproduction. Preserve partial
results and mismatches. Investigate any mismatch from the recorded evidence
before considering a change to the protocol.
