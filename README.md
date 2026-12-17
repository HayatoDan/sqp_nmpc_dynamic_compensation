# SQP NMPC Dynamic Compensation

MATLAB implementation and reproducibility package for the manuscript **Dynamic Compensation of SQP for Nonlinear MPC
With a Finite-Iteration QP Solver**. Nonlinear pendulum NMPC with finite-iteration
ADMM, SQP compensation and a one-update-period direction delay.
This is a numerical illustration, not a new theorem certificate.

## Environment and installation

Baseline: MATLAB R2024b Update 7, Windows 64-bit. Open MATLAB in this repository
root. The reproduction entries install only scoped repository paths and restore
them on return. No personal Documents/MATLAB utilities are required. Do not use
genpath: tests/folder_dialog_stub must never enter the runtime path.

Mode 1 statically requires MATLAB only and the bundled figure utilities.
Mode 2 directly calls idare (Control System Toolbox). Mode 3 additionally uses
patternsearch (Global Optimization Toolbox); static fminbnd is MATLAB built-in.
Optional proof generation/verification requires Symbolic Math Toolbox and
Control System Toolbox. Static analysis of the full orchestration also reports
Optimization and System Identification Toolboxes: minimal licenses per branch
are not yet established. Installed products were version 24.2 in the original
run; testing a fully provisioned installation is not a minimal-license test.
Java is required by hashing/path/cache helpers. Other OS/releases are untested.

## Repository layout

The three entry points are in the root. The functions_for_* directories contain
model, simulation, design, observation and certificate code. reference/paper_run/
contains the original numerical results, reference/figures/ the eight manuscript
PDFs, and external/ the bundled plotting utilities. The tests/ and docs/
directories contain the checks and reproduction records.

## Reproduction

From the repository root:

~~~matlab
% Mode 1: saved data -> eight PDF/PNG/FIG sets, no solver execution
out = reproduce_paper_figures();
% Explicit input and output (must not overlap):
out = reproduce_paper_figures(fullfile(pwd,'reference','paper_run'), ...
                            fullfile(pwd,'outputs','my_figures'));
% Mode 2: five seconds, three fixed full-precision realizations, proof OFF
[runDir,result] = reproduce_paper_simulation(fullfile(pwd,'outputs','fixed'));
% Mode 3: original AUTO searches followed by simulation, proof OFF
[runDir,result] = redesign_compensators(fullfile(pwd,'outputs','redesign'));
% Optional expensive proof stage:
% [runDir,result] = redesign_compensators(fullfile(pwd,'outputs','proof'),'AUTO');
~~~

NONE, OPT_STATIC and OPT (paper name OPT_DYNAMIC) retain the saved identifiers.
Mode 2 loads the saved four dynamic coefficients directly, never reconstructed
from rounded paper values. Modes 2/3 write new timestamped runs and separate
caches; do not point the legacy low-level APIs at reference/. Reference files
are immutable baselines. Modes 1–3 were checked in a fresh local Git clone with the baseline MATLAB.
See [the Phase 3 report](docs/phase3_report.md) for the checks and measured results.

To customize experiments, edit a cfg returned by
paper_release_configuration('FIXED',fullfile(pwd,'outputs','custom')) and call
run_experiment(cfg) within release_environment. Changing cfg changes the
experiment and is not paper reproduction. configuration.m retains the research
AUTO defaults. Existing analysis, plotting, animation and proof APIs remain.

## Expected results and cost

Saved radii: NONE 1.051487486342729, OPT_STATIC 0.97483551468704732,
OPT_DYNAMIC 0.94979862579883612. Initial torque -1.4441960665485367 N m.
Physical initial angle 2 deg, duration 5 s, delta .025 s, N=5,
rhoADMM=.175, 16 ADMM iterations, tauS=.06 s. Coordinate scaling and metadata
are described in docs/reproduction.md and PROVENANCE.md.
Measured in the Phase 3 clone: Mode 1 7.49 s, Mode 2 13.98 s,
Mode 3 80.31 s. The Mode 2/3 times exclude MATLAB
startup but include comparison. The Mode 2 trajectory grids and radii matched
exactly. Mode 3 design performance met the
predeclared criterion. Its coefficient result is reported separately.

Original recorded costs: three simulations 6.60 s; static search 1.79 s;
dynamic search 52.68 s; proof generation plus verification about 302 s.
These are historical single-machine timings, not performance guarantees or
online controller costs. Numeric agreement and PDF binary identity differ;
PDF metadata/rendering can change without changing plotted numbers.

## Tests, licensing and citation

Run tests/validate_release_candidate.m as described in docs/reproduction.md.
The author-owned software is under the [MIT License](LICENSE). The original
MIT notice for tuneFigure and the attribution for saveFigure are in
[Figure utilities](external/LICENSES/NOTICE.md). The reference numerical data
and eight manuscript figure PDFs are under
[CC BY 4.0](reference/TERMS.md).

To cite the software, use Hayato Dan, *SQP NMPC Dynamic Compensation*, version 1.0.0.
Use the [version 1.0.0 DOI](https://doi.org/10.5281/zenodo.25315798) for reproducible citations. See
[CITATION.cff](CITATION.cff) and the [IEEE BibTeX entry](docs/submission/software.bib).

The scripts reproduce the numerical data and plots presented in the paper.
The generated figures may look slightly different because the authors manually
adjusted the final published figures. Figure acceptance covers plotted data,
constraint values, axes and units, and the correspondence of legends to curves.
