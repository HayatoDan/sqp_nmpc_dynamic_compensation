function review=verify_certificate(folder,expectedConfiguration)
    %VERIFY_CERTIFICATE 新source照合＋独立RK4/保持核/全固定反復段/不等式reader。
    [scope,callerFolder]=paper_demonstration_proof.environment; %#ok<ASGLU>
    portable.require_symbolic;
    narginchk(1,2);
    folder=portable.explicit_path(folder,callerFolder);

    if nargin==1
        review=read_proof(folder);
    else
        review=read_proof(folder,expectedConfiguration);
    end
end

function review=read_proof(folder,expectedConfiguration)
    % Release the data scope while the package is still on the MATLAB path.
    dataScope=portable.data_scope(folder); %#ok<NASGU>
    data=portable.load_mat(fullfile(folder,'proof_evidence.mat'));
    e=data.evidence;

    cfg=e.configuration;
    s=nmpc.spec(nmpc.base_config(cfg),cfg.kind,cfg.alpha);
    assert(strcmp(s.kind,'DYNAMIC'),'certificate:DesignScope','Proof requires a dynamic realization');
    c=nmpc.context(nmpc.base_config(s));
    a=e.candidate;
    assert(strcmp(a.modelID,nmpc.key(s)),'certificate:ModelIdentity','Certificate configuration/model signature mismatch');

    if nargin>=2
        cfg=expectedConfiguration;
        expected=nmpc.spec(nmpc.base_config(cfg),cfg.kind,cfg.alpha);
        sameTolerances=isequal([a.cfg.referenceTolerance,a.cfg.rootTolerance], ...
            [expected.referenceTolerance,expected.rootTolerance]);
        assert(strcmp(a.modelID,nmpc.key(expected))&&sameTolerances, ...
            'certificate:WrongConfiguration','Witness is for another configuration');
    end

    assert(isequal(a.cfg,s)&&isequal(full(c.m.Hobjective),a.Hobjective)&&isequal(full(c.m.G),a.G)&&isequal(c.m.b,a.b));
    J=nmpc.jacobian(c,s);
    assert(norm(J-a.Js,'fro')/max(1,norm(a.Js,'fro'))<=1e-9);

    protected=certificate_cache.sources;
    certificate_cache.check_sources(a,struct('protected',protected));

    try
        review=certification.independent_verify(e);
        % The low-level reader's historical descriptor names its baseline lift.
        % Report the actual current lift dimension without altering any inequality.
        review.method=sprintf('Independent explicit-RK4,Horner/full%d held lift,alternate exact residuals and scalar inequalities',2+3*c.p);
    catch err
        failure=struct('status','INCOMPLETE','identifier',err.identifier,'message',err.message,'stack',err.stack);
        portable.write_json(fullfile(folder,'failed_independent_verification.json'),failure);
        rethrow(err);
    end

    portable.write_json(fullfile(folder,'independent_review.json'),certification.json_bounds(review));
    fprintf('Independent canonical exact-source verification:PASS\n');
end
