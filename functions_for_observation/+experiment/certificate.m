function r=certificate(c,flat,cfg,linear,resultDir,deps)
    % The verified cache stays in certificate_cache. Attempt history also
    % records the outcomes that cannot enter its verified evidence store.
    realRun=nargin<6;
    if realRun
        deps=struct('generate',@paper_demonstration_proof.run_certificate,'verify',@paper_demonstration_proof.verify_certificate,'match',@assessment.match);
    end
    readVerified=realRun||(isfield(deps,'readVerified')&&isequal(deps.readVerified,true));
    timer=tic;
    r=struct('mode',cfg.certificate.mode,'status','NOT_REQUESTED','cache','BYPASSED', ...
        'key','','baseKey','','attemptFolder','','folder','','workFolder','','verifiedEntry','','priorVerifiedEntry','', ...
        'reason','','reusable',false,'producerStatus','NOT_RUN','verificationStatus','NOT_RUN', ...
        'generationCalls',0,'verificationCalls',0,'stage','PREFLIGHT','error',struct, ...
        'guarantees',struct,'physicalRadius',[],'source',struct,'timings', ...
        struct('lookup',0,'producer',0,'verification',0,'registration',0,'total',0));
    if strcmp(r.mode,'OFF'), return; end
    if isempty(flat)||isempty(linear)
        r.reason='No usable realization was resolved';
        return;
    end
    if ~strcmp(linear.status,'COMPLETE')
        r.status='EXECUTION_ERROR';
        r.reason='No usable complete matrix';
        r.error=linear.error;
        return;
    end
    J=linear.record.J;
    base=certificate_cache.identity(c,flat,J);
    numerics=rmfield(cfg.certificate,'mode');
    source=experiment.source_identity({'functions_for_observation/+experiment/certificate.m', ...
        'functions_for_observation/+experiment/proof_failure.m'});
    identity=struct('schema','experiment-alpha-proof-v3','baseKey',base.key, ...
        'dataDigest',base.dataDigest,'settingsWire',base.settingsWire,'protected',{base.protected}, ...
        'implementation',{base.implementation},'source',source,'numerics',numerics, ...
        'environment',experiment.environment_identity,'actualProducerAndReader',readVerified);
    r.baseKey=base.key;
    r.key=certificate_cache.digest(identity);
    % Keep the full legacy validation contract. Its key is additionally
    % scoped by the environment and Task304 policy, with no weaker check.
    verifiedIdentity=base;
    verifiedIdentity.key=r.key;
    verifiedRoot=fullfile(cfg.storage.cacheRoot,'proof');
    root=verifiedRoot;
    if ~realRun, root=fullfile(cfg.storage.cacheRoot,'test-proof'); end
    history=fullfile(root,'history');
    lookupTimer=tic;
    entry=[];
    if readVerified
        [entry,~,r.reason]=certificate_cache.lookup(verifiedRoot,c,flat,J,verifiedIdentity);
    end
    if ~isempty(entry)
        r.priorVerifiedEntry=entry.folder;
        if strcmp(r.mode,'AUTO')
            r=verified(r,entry,linear,c);
            r.timings.lookup=toc(lookupTimer);
            r.timings.total=toc(timer);
            return;
        end
    end
    if strcmp(r.mode,'AUTO')
        [hit,why]=experiment.attempt_lookup(history,r.key,identity);
        if ~isempty(hit)
            current=r;
            r=hit.result;
            r.mode=current.mode;
            r.cache='CACHED_FAILURE';
            r.attemptFolder=hit.attemptFolder;
            r.generationCalls=0;
            r.verificationCalls=0;
            r.timings=struct('lookup',toc(lookupTimer),'producer',0,'verification',0,'registration',0,'total',toc(timer));
            r.priorVerifiedEntry=current.priorVerifiedEntry;
            return;
        end
        r.reason=strjoin({r.reason,why},' / ');
    end
    r.timings.lookup=toc(lookupTimer);
    [attempt,~]=experiment.attempt_start(history,r.key,identity);
    r.attemptFolder=attempt;
    r.cache='COMPUTED';
    r.source=identity;
    target=struct('configuration',flat,'numerics',numerics,'J',J,'spectrum',linear.record.summary, ...
        'realization',linear.realization,'transform',linear.transform);
    save(fullfile(attempt,'target.mat'),'target','-v7');
    summary=linear.record.summary;
    if ~strcmp(flat.kind,'DYNAMIC')||sign(flat.alpha(2))==sign(flat.alpha(3))|| ...
            flat.alpha(3)==0||size(J,1)>numerics.maximumDimension
        r.status='UNSUPPORTED';
        r.error=struct('identifier','experiment:CertificateScope', ...
            'message','Proof requires dynamic Alpha with positive DC gain below direct gain and a lift within maximumDimension');
    elseif ~strcmp(summary.classification,'SCHUR_NUMERICAL')|| ...
            summary.radius+max(summary.resolutionBudget,numerics.schurMargin)>=1
        r.status='NOT_SCHUR';
        r.error=struct('identifier','experiment:SchurGate', ...
            'message','Numerical Schur gate or declared safety margin not met');
    else
        r=compute(r,deps,flat,c,J,verifiedIdentity,root,realRun,resultDir,linear);
    end
    r.reusable=ismember(r.status,{'NOT_SCHUR','UNSUPPORTED','CERTIFICATE_FAILED','VERIFICATION_FAILED'});
    r.timings.total=toc(timer);
    receipt=struct('key',r.key,'identity',identity,'priority',0,'reusable',r.reusable, ...
        'status',r.status,'result',r);
    if r.reusable&&~isempty(r.workFolder)
        receipt.artifactFolder=r.workFolder;
        receipt.artifacts=certificate_cache.inventory(r.workFolder);
    end
    experiment.attempt_finish(attempt,receipt);
end

function r=compute(r,deps,flat,c,J,identity,root,realRun,resultDir,linear)
    % The working evidence lives in an append-only sibling of the receipts.
    % A short path also accommodates MATLAB's Windows MAT-file I/O.
    parent=fullfile(root,'work',erase(char(java.util.UUID.randomUUID),'-'));
    mkdir(parent);
    r.workFolder=parent;
    r.stage='GENERATION';
    r.generationCalls=1;
    r.producerStatus='RUNNING';
    stage_record(r,parent);
    timer=tic;
    try
        fprintf('Certificate generation started\n');
        [r.folder,candidate]=deps.generate(flat,parent);
        r.timings.producer=toc(timer);
        r.producerStatus=candidate.status;
        if ~strcmp(candidate.status,'FULL_POSITIVE_RADIUS_REAL_SOURCE_CERTIFICATE')
            r.error=candidate;
            r.status=experiment.proof_failure(candidate,'GENERATION');
            return;
        end
        r.stage='IDENTITY';
        deps.match(c,flat,r.folder);
        evidenceHash='';
        if realRun
            evidenceHash=proof_hash(r.folder);
        end
        r.stage='VERIFICATION';
        r.verificationCalls=1;
        r.verificationStatus='RUNNING';
        stage_record(r,parent);
        fprintf('Independent verification started\n');
        timer=tic;
        try
            review=deps.verify(r.folder,flat);
            if isequal(review.passed,false)
                error('experiment:ReviewRejected','Independent verifier explicitly rejected the evidence');
            end
            assert(isequal(review.passed,true),'experiment:InvalidReview','Incomplete verification response');
        catch err
            r.timings.verification=toc(timer);
            r.verificationStatus='FAILED';
            r.error=experiment.error_info(err);
            r.status=experiment.proof_failure(r.error,'VERIFICATION');
            if realRun&&strcmp(r.status,'VERIFICATION_FAILED')&&~strcmp(proof_hash(r.folder),evidenceHash)
                r.status='EXECUTION_ERROR';
                r.error.evidenceChangedDuringVerification=true;
            end
            return;
        end
        r.timings.verification=toc(timer);
        r.stage='EVIDENCE_CHECK';
        assert(realRun,'experiment:TestEvidence','Injected evidence cannot be registered as verified');
        assert(strcmp(proof_hash(r.folder),evidenceHash),'experiment:EvidenceChanged','Proof changed during independent review');
        evidence=certificate_cache.check_evidence(r.folder,c,flat,J,identity);
        r.verificationStatus='PASSED_THIS_RUN';
        r.status='VERIFIED';
        r.guarantees=evidence.guarantees;
        r.physicalRadius=physical_radius(evidence.guarantees,linear,c);
        provenance=struct('kind','FRESH_READER','readerRan',true,'reviewPassed',true, ...
            'originalRun',resultDir,'originalProof',r.folder,'originalReview', ...
            fullfile(r.folder,'independent_review.json'),'verifiedAt',experiment.utc);
        r.stage='REGISTRATION';
        timer=tic;
        try
            entry=certificate_cache.register(root,r.folder,c,flat,J,identity,provenance);
            r.verifiedEntry=entry.folder;
            r.stage='COMPLETE';
        catch err
            r.error=experiment.error_info(err);
        end
        r.timings.registration=toc(timer);
    catch err
        if strcmp(r.stage,'GENERATION')
            r.timings.producer=toc(timer);
            r.producerStatus='FAILED';
        end
        r.error=experiment.error_info(err);
        r.status=experiment.proof_failure(r.error,r.stage);
    end
    % Generation failures return before this function's end, so receipt
    % inventory is attached by the caller for every completed outcome.
end

function stage_record(r,parent)
    stage=struct('state',r,'work',parent,'utc',experiment.utc);
    save(fullfile(r.attemptFolder,[lower(r.stage),'.mat']),'stage','-v7');
end

function hash=proof_hash(folder)
    scope=portable.data_scope(folder); %#ok<NASGU>
    hash=portable.hash_file(fullfile(folder,'proof_evidence.mat'));
end

function r=verified(r,entry,linear,c)
    r.cache='HIT';
    r.status='VERIFIED';
    r.stage='COMPLETE';
    r.verifiedEntry=entry.folder;
    r.folder=entry.evidenceFolder;
    r.producerStatus=entry.record.producerStatus;
    r.verificationStatus='PASSED_PREVIOUSLY';
    r.guarantees=entry.record.guarantees;
    r.source=entry.manifest.provenance;
    r.physicalRadius=physical_radius(entry.record.guarantees,linear,c);
end

function v=physical_radius(guarantees,linear,c)
    value=paper_output.scale_radius(struct('evidence',guarantees),linear.transform,paper_output.coordinates(c));
    v=value.rv;
end
