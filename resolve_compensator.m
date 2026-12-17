function entries=resolve_compensator(cfg)
    % Design-only entry. Copy entries(k).alpha into a MANUAL item.
    [env,callerFolder]=paper_demonstration_proof.environment; %#ok<ASGLU>
    if nargin==0, cfg=configuration; end

    [flat,cfg]=experiment.configuration(cfg,callerFolder);
    entries=experiment.resolve(flat,cfg);
end
