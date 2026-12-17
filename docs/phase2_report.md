# Phase 2 work report (2026-12-17)

## Scope and local location

Completed as an independent local Git repository named
sqp_nmpc_dynamic_compensation, adjacent to the research sqp_nmpc_sim checkout.
No remote is configured. No GitHub publication, Release, Zenodo registration,
DOI creation, paper editing, or Phase 3 execution occurred.
Extraction source: c2e487a217c3d5d3767eb180316af4d6a1435334, clean worktree.
Paper HEAD a0f7005ec3f374a84d2dfff5a6a60d4eee1e0681; figure utility HEAD
8e189ee89aa025dd6f90db3d804f01765dac5475; utility checkout was clean.
The paper checkout itself was not located, so its local worktree state is unknown.

## Included, changed and excluded

All 147 files in the four computational function directories and all three
proof entry files are byte-identical to extraction source (see extraction manifest).
All legacy public entries and tests remain. configuration.m is unchanged.
Added three reproduction entries, scoped runtime setup, output/reference guards,
saved fixed/AUTO configuration adapter, independent packaging verifier,
English README/SUMMARY/PROVENANCE/guides, MIT license, citation metadata and
reference manifests. my_plot_overlap is now an argument-driven function with
standard explicit-handle legends, larger style and explicit output.
The optional my_plot fallback uses standard legend instead of legendx.
The legacy experiment-name test now expects the actual three_comp default.

Selected reference MATs retain all numerical values. Original and packaged
SHA-256 values plus redacted metadata field paths are recorded. Absolute
machine paths become source-relative/local-path markers, never fictitious
execution commits. No original data, cache, source or history was edited.
No design/proof cache, unrelated runs, original FIG objects, private manuscript,
legacy task reports, or third-party legendx source is included.

The historical saved paper FIGs revealed manual legend positioning beyond the
script's best placement. Only layout metadata was extracted, with source hashes;
apply_paper_layout restores it. This is a packaging discovery, not an algorithm
or simulation-condition change. Data/figures remain excluded from the MIT grant
pending the author's distribution/reuse decision. Local tuneFigure keeps its
third-party copyright/MIT; local saveFigure is author-owned MIT.

## Validation performed

MATLAB R2024b Update 7 / win64, using restoredefaultpath for independent runtime
checks and restoring the user's prior path afterward:

- validate_release_candidate passed: exact fixed coefficients loaded from saved
  entries, AUTO search settings equal saved input, certificates OFF by default,
  configuration validation, local dependency resolution, protected output paths,
  validate_compensator_configuration and validate_experiment_name.
- Mode 1 generated all eight PDF/PNG/FIG sets under outputs/paper_figures.
  First measured run took 9.6831866 seconds (local observation only).
- Independent decoded-data comparison: 6,083 numeric/logical leaves equal to
  originals, and zero remaining absolute-path strings in decoded selected MATs
  and JSON. Shapes/classes and unchanged nonpath strings were also checked.
- Original saved FIG versus generated FIG: all eight passed plot X/Y arrays,
  line/constraint values, names/order, color/style/width, axes scales/limits,
  labels/fonts/grid and legend name/order/location checks. Layout positions and
  ticks are additionally checked by tools/validate_packaging. Manual legend positions match exactly. The OPTs decay legend retains Location=best; its rendered position differs from the stored FIG by [0.01539,-0.02168,0,-0.03763] in normalized units. This automatic-placement/rendering difference was recorded at the initial Phase 2 review; it is not counted as exact geometry agreement. A regenerated
  optimized-angle PNG was visually inspected.
- Static Mode 1 requiredFilesAndProducts: MATLAB only; every resolved source
  file is within this repository. New orchestration entries had zero Code
  Analyzer messages; adapted legacy plotting retained nonfatal legacy-style
  messages (unused variables/semicolon/style), with no parse failure.
- Byte comparisons confirm unchanged computation/proof modules, original
  source data hashes and copied figure PDF bytes. Raw UTF-8/UTF-16 privacy scan
  found no user-path, username, private-key or GitHub-token patterns; decoded
  MAT scanning is a separate check. This is a scoped scan, not a claim that
  every possible secret format has been exhaustively detected.

No full Mode 2 simulation, Mode 3 search, or proof generation/verification was
run. The relevant lightweight tests do not launch these computations.
Plots are compared by data and graphic properties; fresh PDF byte identity is
not required because PDF metadata/output conditions can vary. Initial layout
comparison failed on manual legend locations; the failure is explained above
and the final comparison passes the data/style/name/order/Location checks and manual-position checks after applying extracted layout metadata. Automatic best placement is qualified above, not silently treated as exact pixel agreement.

## Use, dependencies and size

See README for exact commands: reproduce_paper_figures, reproduce_paper_simulation,
redesign_compensators. Mode 2 directly uses stored alphaA/B/C/D, MANUAL mode and
proof OFF. Mode 3 preserves AUTO ranges/grids/policies and can enable proof via
its second argument. New outputRoot receives results and cache; reference is
protected from these wrappers. Historical result identifiers retain OPT as
the paper's OPT_DYNAMIC.

Mode 1 MATLAB-only is supported by static analysis and this clean-path run.
Mode 2 directly needs Control System (idare), dynamic design Global Optimization,
optional proofs Symbolic Math. Full orchestration's static analyzer also lists
Optimization/System Identification; license-minimal environments are untested.
No GPU or specialized hardware requirement was identified.

Reference files occupy about 30 MB on disk before Git compression (exact
inventory is available from the repository); MAT reserialization changes file
sizes/compression, not the numerical arrays. Only one selected run and eight
paper PDFs are included. Generated outputs are ignored. Fresh output FIGs may
contain local metadata and must not be inadvertently included in a release.

## Author decisions and Phase 3

Confirm distribution/reuse terms for reference data and paper figures, full
paper author order/citation details, eventual public repository URL/DOI and
supported OS/toolbox subset. Citation currently identifies software author
Hayato Dan only and contains no invented publication details or DOI.
Public clearance remains pending; this is a local review candidate.

Phase 3 must independently run full-duration fixed-coefficient comparisons,
predeclare numerical trajectory tolerances, verify initial torque and delayed
indexing, spectra, constraints/events and decay, then run bounded AUTO redesign
and assess coefficient versus performance agreement separately. Optional proof
execution should have its own time/memory budget and validation. Test minimal
licenses, fresh-clone/ZIP execution, and any claimed alternate OS/releases.
Do not relax tolerances or alter scientific conditions to hide failures.

## Progress toward Theorem 3 / Corollary 2

This phase prepares reproducible software, not a new theorem verification.
No new local-uniform bounds, condition (53), Delta(T_u), rho(M_Tu), or fixed-solver
decreasing-T_u experiment was established. The next shortest step is the
separately authorized Phase 3 reproduction test, not further solver diagnostics.

## Historical strict geometry check and automatic-review stop

The initial packaging comparison passed 6,083 numeric/logical leaves, zero decoded
absolute paths, all eight plot arrays/line styles, axes limits/scales/fonts/grid,
labels and legend names/order/Location. A subsequent stronger comparison added
axes Position/XTick/YTick and legend Position. It found the automatic best legend
geometry difference documented above; manual legend positions were retained.
The final stronger comparison still fails with `Axes styles differ`. The affected
Position/tick fields have NOT been localized and no success is claimed for them.
At initial delivery tools/validate_packaging.m contained a failing strict
geometry test. Do not interpret its figuresEqual result from the earlier, narrower
check as passing this stronger test. No threshold or scientific condition was
relaxed to conceal the remaining axes discrepancy.

An attempt to add printing of the differing axes properties was rejected by
automatic approval review, citing the project's stop-and-ask rule after repeated
non-theorem diagnostics. No workaround was used. Further diagnostic specialization
was stopped; this does not block reviewing the extracted repository, configuration
entries, numeric preservation, privacy manifests or generated figures. Exact axes/tick geometry was left unresolved at initial delivery.
Phase 2 is delivered with this disclosed validation limitation; full reproduction
and all searches remain deferred. No new scientific acceptance is asserted.

## Phase 2 closeout decision

The author reviewed this report and confirmed that some published figures received
final manual adjustments. Figure acceptance now requires matching plotted data,
constraint values, axis quantities, units, scale, time and displayed data ranges,
and correspondence between legend labels and their graphics. Axes positions, tick
placements, legend coordinates, margins and PDF byte or pixel identity do not affect
acceptance. The prior strict geometry failure is retained above as historical evidence.
Numerical acceptance is unchanged. The existing saved legend layout is retained.
