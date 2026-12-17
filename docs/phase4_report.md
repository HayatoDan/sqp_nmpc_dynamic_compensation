# Phase 4 publication record

**SQP NMPC Dynamic Compensation** by Hayato Dan was released as version 1.0.0 on 17 December 2026.
The manuscript remains unpublished.

- [Public repository](https://github.com/HayatoDan/sqp_nmpc_dynamic_compensation)
- [GitHub Release](https://github.com/HayatoDan/sqp_nmpc_dynamic_compensation/releases/tag/v1.0.0) at commit 721959b3a2b001b2ce89f3ddad4346e2fe5d37da
- [Zenodo open software record](https://zenodo.org/records/25315798)
- Version DOI for citation: [10.5281/zenodo.25315798](https://doi.org/10.5281/zenodo.25315798)
- Concept DOI for all versions: [10.5281/zenodo.25315797](https://doi.org/10.5281/zenodo.25315797)

## Audit and licensing

The numerical baseline is Phase 3 commit 13b0fb03bc1b75ab3980259e2c113b18266456ec.
Phase 4 changes publication metadata, documentation and reference license terms.
The Phase 3 settings, algorithm, reference arrays and eight PDF bytes are carried forward.
Phase 3 measured reproduction for all three modes on MATLAB R2024b Update 7 / Windows.

Author-owned software including saveFigure is MIT. The bundled tuneFigure keeps
the original larking95 copyright and MIT notice. The numerical reference data and
eight manuscript PDFs are CC BY 4.0. MATLAB and the optional toolbox binaries are
obtained separately. Standard MATLAB legend is used for the reproduced plots.

Git publication uses a fresh snapshot history to keep local Git identities
out of public history. Technical provenance and verified commit identifiers are
retained in PROVENANCE.md. The candidate history remains local.

## Pre-publication checks

The tracked-file audit covered 227 publication candidate files. It checked the
Phase 3 diff against a documentation and metadata allowlist, recomputed all
packaged reference and utility hashes, checked relative Markdown targets,
parsed JSON and checked the expected CFF fields and YAML structure. The raw-byte
scan found no matching home-path, local username or common credential pattern.
PDF metadata inspection found no author/title entries, active JavaScript or
metadata streams. The eight files match the author's simulation-derived
reference plots. No separate third-party figures or plotting code without a
redistribution notice were identified. The historical Phase 3 binary-data and
standalone-execution audit was retained. This is a scoped inspection rather than
a claim about every possible credential representation or third-party right.

Publication uses a single-root main branch with an audited release tree.
The local pre-publication commits and author identities are outside this branch.

The Git-only ZIP of snapshot 085d12c6179d129cb029effe078f578c3e10bb87 was
extracted into a separate directory. On R2024b Update 7 / win64, with the
personal userpath removed, validate_release_candidate passed and Mode 1
regenerated eight PDFs in 5.93 s. Modes 2 and 3 retain their Phase 3 evidence.
No source, MAT or PDF blob differs from the verified Phase 3 tree.

## Publication and archive verification

GitHub reported a public v1.0.0 release at 05:16:11 UTC. The Zenodo GitHub
webhook was enabled before publication. Zenodo issued an open Software record
with one creator, Hayato Dan, and version 1.0.0. Its related identifier points
to the exact GitHub tag. The record uses MIT for the software and documents
CC BY 4.0 for the reference data and figure PDFs.

The version DOI and concept DOI both resolved over HTTPS. The downloaded ZIP
matched Zenodo’s advertised MD5. All 227 archived file names and SHA-256
values matched the Git v1.0.0 tree, including the eight manuscript figure PDFs.
The release date was recorded in CITATION.cff before tagging. README, DOI
metadata and submission files were added on main after release.

## Manuscript submission material

The [OJ-CSYS author guidelines](https://ojcsys.github.io/pages/authorguidelines.html)
call for reproduction instructions, a SUMMARY and license information, and give
a DOI citation and repository-link text file as a submission route.
Use the [BibTeX entry](submission/software.bib) and the
[PaperPlaza repository file](submission/code_repository.txt).

Proposed Section V sentence:

> The MATLAB code and reference data for the numerical simulations are available
> in the archived software release \cite{dan2026sqpnmpc}.

Phase 3 remains the evidence for full simulation and redesign. Minimal MATLAB
Toolbox configurations and other environments remain unverified. The research
and manuscript repositories were left unchanged.
