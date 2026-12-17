# Provenance

The development repository sqp_nmpc_sim contains the original
experiments/paper_demonstration package. Extraction commit
c2e487a217c3d5d3767eb180316af4d6a1435334 (clean worktree at extraction).
Original per-file hashes: reference/provenance/extraction_sources.json.
Manuscript source repository sqp-nmpc-paper, commit
a0f7005ec3f374a84d2dfff5a6a60d4eee1e0681, Section V and pendulum supplement.

The original run was three_comp/experiment_20261204_122608_361c65fd,
2026-12-04 03:26:08.935--03:32:17.438 UTC. Recorded execution HEAD:
e61818d02c3725298c6fe645eac209760ed3d011. Its configuration snapshot uses
experimentName=three_comp while that commit uses default; the runtime worktree
was not identical to recorded HEAD. Source hashes from execution remain in
context.mat/source.files. Trajectory production, subsequent plotting and this
public-candidate packaging are distinct source versions.

The eight reference PDF bytes match the paper repository's figures/ blobs.
They came from the run's fig_for_paper_large directory. Original plotting used
my_plot_overlap.m (author confirmed); exact historical path resolution and
plotting operations are not fully recorded. Extraction commit includes larger
style and autosave=no. Candidate plotting uses larger, explicit output, autosave=yes
and standard MATLAB legend with explicit handles. Numerical transformations
and plotting limits remain unchanged. Optional my_plot no longer calls legendx.

Full-precision coefficients come from resolved_configuration.mat/entries.alpha;
dynamic search.alpha also stores alphaDC. Dynamic realization is
[22.096782638792376,1,-28.845296148957562,2.7384196342643623]; static gain
1.247505004140014; NONE gain 1. These are not inferred from rounded paper values.

Bundled author-local tuneFigure/saveFigure versions and SHA-256 are recorded in
external/figure_sources.json. Upstream baseline is
8e189ee89aa025dd6f90db3d804f01765dac5475; local variants differ. Copyright and MIT
attribution are in external/LICENSES/. Third-party legendx is excluded.

Data conversion: tools/prepare_reference.m copies selected files and recursively
replaces machine-local absolute path strings with source-relative or local-path
markers. Numeric/logical arrays are not transformed. Original and packaged
hashes plus field locations are in reference/provenance/data_manifest.json.
Source configuration snapshot is copied verbatim. Stored proof receipts remain
historical records; associated proof/design caches are excluded. The research
originals remain untouched. Reference metadata is no longer a reusable cache.

Baseline recorded MATLAB: 24.2.0.3070828 (R2024b) Update 7, win64, one computational
thread; installed toolbox versions 24.2; Intel oneAPI MKL 2024.1, LAPACK 3.11.0.
No MATLAB license number is intentionally included. See docs/phase2_report.md
for the original packaging review and docs/phase3_report.md for the numerical tests.

Validation identified manual legend positions (Location=none) in the original
saved paper FIGs. reference/provenance/paper_figure_layout.mat stores only the
legend location, units and position extracted from those files. apply_paper_layout
applies these after larger styling. Original FIG/PDF hashes and the derived
layout hash are in figure_manifest.json. No original FIG objects are bundled.

Phase 3 used local clone commit 13b0fb03bc1b75ab3980259e2c113b18266456ec
and R2024b Update 7 / win64. The checked-out reference dataset retained all
original packaged bytes. Runs experiment_20261217_135206_58a40d98 (fixed) and
experiment_20261217_135247_79532245 (fresh AUTO) are documented in docs/phase3_report.md.
The phase used the author-approved scientific figure criteria and retained the
original paper figures, numeric data, and layout restoration.
