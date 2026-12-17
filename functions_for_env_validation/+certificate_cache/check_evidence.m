function record=check_evidence(folder,c,cfg,J,identity)
    %CHECK_EVIDENCE 軽量な適用性照合。symbolic producer/readerを呼ばない。
    certificate=jsondecode(fileread(fullfile(folder,'certificate.json')));
    review=jsondecode(fileread(fullfile(folder,'independent_review.json')));
    assert(strcmp(certificate.status,'FULL_POSITIVE_RADIUS_REAL_SOURCE_CERTIFICATE')&& ...
        isfield(review,'passed')&&isequal(review.passed,true),'cache:NotVerified','Positive producer and passed reader required');
    % candidate.matは数値配列のみ。巨大なsymbolic proof_evidenceはhashだけ検査する。
    loaded=load(fullfile(folder,'candidate.mat'));
    a=loaded.candidate;
    certificate_cache.check_sources(a,identity);
    saved=load(fullfile(folder,'current_jacobian.mat'));
    assessment.match(c,cfg,folder,a,saved);
    original=certificate_cache.identity(c,a.cfg,J);
    assert(strcmp(original.settingsWire,identity.settingsWire),'cache:SettingsMismatch','Mathematical settings differ');
    assert(strcmp(certificate_cache.encode(a.Js),certificate_cache.encode(J))&& ...
        strcmp(certificate_cache.encode(saved.record.J),certificate_cache.encode(J)), ...
        'cache:JacobianMismatch','Full source Jacobian binary data differ');
    pairs={a.J0,c.J0;a.S,c.S;a.Rx,c.Rx;a.wstar,c.wstar;a.permutation,c.P;a.Cu,c.Cu; ...
        saved.record.S,c.S;saved.record.Pf,c.m.Pf};
    for k=1:size(pairs,1)
        assert(strcmp(certificate_cache.encode(pairs{k,1}),certificate_cache.encode(pairs{k,2})), ...
            'cache:DerivedMismatch','Original KKT/warm/readout/Pf data differ');
    end
    % 保証量JSONは検証済みartifactのhashで保護し、manifestと完全一致させる。
    guaranteeFields={'rCert','ellipsoidLevel','innerRadius','outerRadius','qSource','qEff','theta','physicalDecayRateLower','intersamplePrefactor'};
    guarantees=struct;
    % json_bounds(sym)はSymbolicを必要とするためhitでは呼ばない。保存JSONを使用。
    for name=guaranteeFields
        guarantees.(name{1})=certificate.(name{1});
        assert(isstruct(guarantees.(name{1}))&&isfield(guarantees.(name{1}),'numerator')&& ...
            isfield(guarantees.(name{1}),'denominator'),'cache:Guarantee','Missing exact rational guarantee');
    end
    record=struct('producerStatus',certificate.status,'guarantees',guarantees,'review',review);
end
