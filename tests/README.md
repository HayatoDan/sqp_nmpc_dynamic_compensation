# Tests

validate_release_candidate is the Phase 2 lightweight entry. No searches or
full-period simulations run. validate_compensator_configuration and
validate_experiment_name can run independently; the latter now expects the
retained three_comp default. validate_alpha_realization builds numerical models.
validate_saved_selection needs disposable run/other/legacy fixtures and writes
analyses/figures. validate_paper_demonstration requires a historical freshFile
fixture and verified proof data; validate_proof_integrity injects damage into
isolated copies only. These legacy fixture tests are retained, not claimed as
standalone release tests. Never add folder_dialog_stub to the runtime path.
