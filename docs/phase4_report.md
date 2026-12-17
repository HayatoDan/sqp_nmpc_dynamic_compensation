# Phase 4 publication record

The package is prepared for the first release of **SQP NMPC Dynamic Compensation** by Hayato Dan.
Version 1.0.0 is intended for the public repository below. The manuscript remains
unpublished and its files are outside the scope of this release.

- Public repository: https://github.com/HayatoDan/sqp_nmpc_dynamic_compensation
- GitHub Release, Zenodo record, version DOI and concept DOI: awaiting publication.
- Release date in CITATION.cff: to be added on the actual release date.
- PaperPlaza file and IEEE BibTeX: to be finalized from the verified version DOI.

## Audit and licensing

The numerical baseline is Phase 3 commit 13b0fb03bc1b75ab3980259e2c113b18266456ec.
Phase 4 changes publication metadata, documentation and reference license terms.
The Phase 3 settings, algorithm, reference arrays and eight PDF bytes are carried forward.
Phase 3 measured reproduction for all three modes on MATLAB R2024b Update 7 / Windows.

Author-owned software including saveFigure is MIT. The bundled tuneFigure keeps
the original larking95 copyright and MIT notice. The numerical reference data and
eight manuscript PDFs are CC BY 4.0. MATLAB and the optional toolbox binaries are
obtained separately. Standard MATLAB legend is used for the reproduced plots.

Git publication will use a fresh snapshot history to keep local Git identities
out of public history. Technical provenance and verified commit identifiers are
retained in PROVENANCE.md. The candidate history remains local.

## Release sequence

The HayatoDan authentication was restored. The owner lookup found no existing repository. The public repository was created, its topics and description were verified, and the audited main branch was pushed. The next step is to sync and enable it in
[Zenodo GitHub settings](https://zenodo.org/account/settings/github/). Confirm the
integration before adding the actual publication date, tagging v1.0.0 and publishing
the GitHub Release **v1.0.0 — Initial release**. Verify the resulting archive,
commit and DOI from the public record.

The [OJ-CSYS guidelines](https://ojcsys.github.io/pages/authorguidelines.html)
call for a SUMMARY, reproduction README, license and dependency information.
The repository URL and version DOI will go in the submission text file.

Proposed Section V sentence after registration: “The MATLAB code and reference data
for these simulations are available in the archived software release [software reference].”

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

Publication will use a single-root main branch with an audited release tree.
The local pre-publication commits and author identities are outside this branch.

The Git-only ZIP of snapshot 085d12c6179d129cb029effe078f578c3e10bb87 was
extracted into a separate directory. On R2024b Update 7 / win64, with the
personal userpath removed, validate_release_candidate passed and Mode 1
regenerated eight PDFs in 5.93 s. Modes 2 and 3 retain their Phase 3 evidence.
No source, MAT or PDF blob differs from the verified Phase 3 tree.
