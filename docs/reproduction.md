# Reproduction details

Physical x = diag(.2,1)*implementation x, physical torque = implementation input.
Implementation Q=diag(20,2) corresponds to physical diag(500,2). p order is
[primal; inequality multipliers; equality multipliers]. Multipliers transform
as covectors; see functions_for_observation/+paper_output/coordinates.m.
The plotting field q.physical still contains implementation coordinates.
The plotted distance uses p-p*(0), warm-w*, held d and chi (if dynamic), all
transformed to physical coordinates. The map linearization uses p-p*(x).

From the root, lightweight checks can be run using:
~~~matlab
addpath(fullfile(pwd,'tests'));
summary = validate_release_candidate();
~~~
The tests verify fixed/AUTO setup, protected output paths, reference numeric
values and local dependencies without running a search or full simulation.
Legacy maintenance tests remain; some require disposable saved runs or proof
fixtures from earlier research tasks. See tests/README.md before running them.

The Phase 3 numerical protocol and results are in [the protocol](phase3_protocol.md)
and [the report](phase3_report.md). From the repository root you can compare an
existing run by adding tools/ to the path and calling
validate_numerical_reproduction(runDir,'FIXED') or
validate_numerical_reproduction(runDir,'REDESIGN'). The Windows supervisor
tools/run_phase3.ps1 records resource limits and exit status in outputs/validation.
Run it only with an unused outputs/p3m2 or outputs/p3m3 directory.
