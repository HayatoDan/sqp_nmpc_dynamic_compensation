function match(c,cfg,folder,a,data)
    %MATCH Compare the actual simulated objective,not only config-input hashes.
    if nargin<4
        loadProof=load(fullfile(folder,'proof_evidence.mat'));
        a=loadProof.evidence.candidate;
    end
    if nargin<5
        data=load(fullfile(folder,'current_jacobian.mat'));
    end
    assert(strcmp(a.modelID,nmpc.key(cfg)),'assessment:ModelMismatch','Proof model differs');
    assert(isequal(a.Hobjective,full(c.m.Hobjective))&&isequal(a.G,full(c.m.G))&&isequal(a.b,c.m.b), ...
        'assessment:ObjectiveMismatch','Proof is not the actual simulated OCP');
    assert(isequal(data.record.Pf,c.m.Pf)&&strcmp(data.record.facts.terminalPfFingerprint,c.facts.terminalPfFingerprint), ...
        'assessment:PfMismatch','Actual idare terminal coefficients differ');
    protected=certificate_cache.sources;
    certificate_cache.check_sources(a,struct('protected',protected));
end
