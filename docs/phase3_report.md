# Phase 3 reproduction report

Tested commit: 13b0fb03bc1b75ab3980259e2c113b18266456ec. The reproduction
ran in a fresh local Git clone named sqp_nmpc_phase3_check with MATLAB
24.2.0.3070828 (R2024b Update 7) on Windows 64-bit. MATLAB used its default
path plus the clone and its scoped package directories. The plotting and
simulation entry points used the clone's own sources, outputs and cache paths.
A separate dependency check resolved all ten Mode 1 sources and all 140 sources for each numerical entry inside the clone. The original research repository was used only by the independent packaging
comparison to read historical FIGs and original archived data.

The [protocol](phase3_protocol.md) was committed before the runs. The
[machine-readable results](phase3_results.json) retain all check-level verdicts,
errors and resource measurements. The run artifacts and stdout/stderr logs are
in the verification clone's ignored outputs/ directory.

## Mode 1 and Phase 2 closeout

Eight PDFs, PNGs and FIGs regenerated in 7.49 s. The scientific comparison against
the historical FIGs passed all eight panels. It checked exact plotted numeric
arrays after the physical-coordinate conversion, constraint values, axis meaning
and units, linear/log scales, direction and displayed limits including time range.
Legend verification compared entries with the actual line and constraint objects
bound to them. Manual inspection covered all eight regenerated PNGs. The
three physical NONE panels show the three unconstrained responses and their
limits. The three compensated physical panels show both responses and their
limits. The two distance panels use log scales, and the overlaid decay panel
labels both series. No missing data, misleading label or legibility issue was
observed. All lightweight configuration and local-path checks passed.

The author's closeout decision excludes cosmetic layout from acceptance because
some final paper figures received manual adjustments. The Phase 2 strict geometry
failure remains in the prior report. Manual layout restoration was kept as-is.
No new layout diagnosis or adjustment was made. The independent packaging
check confirmed 6,083 unchanged numeric/logical leaves and zero decoded absolute
paths in the selected MAT/JSON data. On this installation, restoredefaultpath includes the configured MATLAB userpath. The scoped entries placed bundled functions first. Mode 1 and the lightweight checks also passed with the path filtered to MATLAB installation and clone directories only. That Mode 1 run took 5.56 s. Modes 2 and 3 were run once on the scoped default path under the protocol. All 26 files under reference/ matched the
candidate contents and the tracked clone baseline after execution.

## Mode 2, fixed full-precision realizations

Result: **PASS** across 141 predeclared checks.
Three five-second runs (200 updates each) completed with certificate mode OFF.
The run took 13.98 s (28.32 s including MATLAB startup and shutdown). Saved-run identifier: experiment_20261217_135206_58a40d98.
The four dynamic entries and both static gains were bit-for-bit equal to the
stored coefficients. Initial theta was 0.03490658503988659 rad, initial angular
velocity was zero, and initial torque was -1.4441960665485367 N m in all three.
The primal-dual, warm and compensator initializations matched. The initial held
direction was zero. The warm history and the held direction were identical to
the reference. Every terminal warm vector and pending direction was first used
at the next update. Independent analytic old-direction updates gave maximum
errors of 1.754e-14 for p and 1.346e-14 for chi.

| Case | Spectral radius | Radius difference | Oscillation (Hz) | Fitted log-distance slope (1/s) | Distance at 5 s | Events |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| NONE | 1.0514874863427290 | 0.000e+0 | 2.417999 | -0.032213 | 83.04252 | 172 |
| OPT_STATIC | 0.97483551468704732 | 0.000e+0 | 3.062055 | -1.024312 | 0.06105447 | 0 |
| OPT_DYNAMIC | 0.94979862579883612 | 0.000e+0 | 2.166413 | -2.105847 | 0.0002325791 | 0 |

The maximum discrepancy was zero for theta, angular velocity and torque on both
common grids, including the nonconvergent NONE case. All ODE-accepted times and
states also matched exactly in a separate read-only comparison. The lifted
Jacobian, modal frequency and rate, 500-point compensator amplitude/phase,
equilibrium-distance series and detected event times matched with zero maximum
absolute difference. The dynamic compensator peak phase lead was 18.236485 deg.
NONE had 172 recorded events, including all three physical limit exceedances,
projection-branch changes and loss of the reference KKT branch. Both compensated
cases had zero events and positive observed physical margins. The initial
distance was 5.408763573664074. The dynamic case decayed faster than the static
case over the predefined [2,5] s interval.

The trajectory tolerance was atol 1e-7 and rtol 1e-5 per physical component.
Initial quantities used atol 1e-10, sample clocks 1e-12 s, the lifted matrix and
radius 1e-8, and event times 0.00625 s. Decay distance used atol 1e-7 and rtol
1e-4, and fitted slopes used atol 1e-4 per second. The complete list, including
the frequency and analytic held-update tolerances, is in the protocol.
Failed checks: None.

## Mode 3, fresh AUTO design

Design performance: **PASS** across 56 checks.
Coefficient agreement within the predeclared tolerance: **PASS**.
Bit-for-bit coefficient agreement: **yes**.
The fresh checkout started with neither a design cache nor proof artifacts.
Saved status of the static and dynamic designs: COMPUTED / COMPUTED.
Static search used the 101/201 log grids over [0.01,10] and fminbnd. Dynamic
search used the 11^3/9^3 log grids and serial multi-start patternsearch over
alphaA [0.05,50], alphaD [0.01,10] and alphaDC [0.01,10]. The saved solver
options matched the reference exactly. The budgets were 1,000 and 6,000 unique
evaluations. The run took 80.31 s (90.36 s including MATLAB startup and shutdown). Search and setup took
66.88 s and the three simulations
8.96 s. Run identifier: experiment_20261217_135247_79532245.
Full design history, selected coefficients and performance are saved in that run.

| Case | Evaluations, new / original | Spectral radius | Radius difference | Coefficients |
| --- | ---: | ---: | ---: | --- |
| NONE | 0 / 0 | 1.0514874863427290 | 0.000e+0 | Exact |
| OPT_STATIC | 230 / 230 | 0.97483551468704732 | 0.000e+0 | Exact |
| OPT_DYNAMIC | 3566 / 3566 | 0.94979862579883612 | 0.000e+0 | Exact |

| Case | New realization | Original realization | Max coefficient difference |
| --- | --- | --- | ---: |
| NONE | 1.0000000000000000 | 1.0000000000000000 | 0.000e+0 |
| OPT_STATIC | 1.2475050041400140 | 1.2475050041400140 | 0.000e+0 |
| OPT_DYNAMIC | 22.096782638792376, 1.0000000000000000, -28.845296148957562, 2.7384196342643623 | 22.096782638792376, 1.0000000000000000, -28.845296148957562, 2.7384196342643623 | 0.000e+0 |

The dynamic DC design parameter was 1.4330125702369632
versus 1.4330125702369632 in the original.
The radius tolerance was 1e-6 absolute. Coefficients used 1e-7 absolute plus
1e-7 relative. All three redesigned cases completed over [0,5] s. Their
observed event counts were 172, 0, 0.
The fitted slopes were -0.032213, -1.024312, -2.105847 per second.
These are outcomes of the finite saved search and observation window.
Failed performance checks: None.

## Resource envelope and portability

| Run | Supervisor wall time (s) | Sampled private peak (GiB) | Sampled generated data (MiB) |
| --- | ---: | ---: | ---: |
| FIXED | 28.32 | 1.79 | 32.38 |
| REDESIGN | 90.36 | 1.93 | 34.52 |

The supervisor checked 180 s, 4 GiB private memory and 256 MiB generated
data limits at approximately one-second intervals. Both runs completed inside
the configured budgets. These measurements include MATLAB startup costs and
are local observations. Proof generation and verification were outside this run.

MATLAB-only plotting resolved the bundled tuneFigure and saveFigure, and the
standard legend. Fixed simulation uses Control System Toolbox for idare. Dynamic
search uses Global Optimization Toolbox. Legacy static dependency analysis also
lists Optimization and System Identification in some entry point paths. This
verification used an installed toolbox suite. License-minimal configurations,
other operating systems, other MATLAB versions, and a separate ZIP installation
were not tested. The local clone satisfies the requested relocated distribution
check. The existing proof code remains optional and documented.

## Changes and publication decisions

Code changes are limited to the figure acceptance check and reproduction
verification/supervision tools. The numerical algorithm, input settings,
reference data, historical solver history and plotted data transformations were
preserved. The author still needs to confirm reference-data and figure reuse
terms, citation metadata, and the public archive destination before publication.

## Progress toward Theorem 3 / Corollary 2

This work establishes reproducibility of the paper's saved finite numerical
experiment. It does not establish new assumption bounds, condition (53),
Delta(T_u), rho(M_Tu), or a fixed-solver decreasing-T_u experiment. No further
theorem or solver work was undertaken.
