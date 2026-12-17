function summary=validate_paper_demonstration(out,freshFile)
    % Maintenance checks against a full, previously verified Task309 run.
    [scope,caller]=paper_demonstration_proof.environment; %#ok<ASGLU>
    out=portable.explicit_path(out,caller);
    freshFile=portable.explicit_path(freshFile,caller);
    assert(~isfolder(out),'paperTest:Output','Use an unused output directory');
    mkdir(out);
    dataScope=portable.data_scope(out); %#ok<NASGU>
    f=load(freshFile);
    a=load(fullfile(f.resultDir,'compensator_design.mat'),'entries');
    l=load(fullfile(f.resultDir,'linear_analysis.mat'),'linear');
    c=load(fullfile(f.resultDir,'context.mat'),'c');
    k=find(strcmp({f.result.certificate.name},a.entries(2).name));
    prior=struct('spec',a.entries(k).spec,'certificate',f.result.certificate(k).receipt);
    assert(strcmp(prior.certificate.status,'VERIFIED'));
    summary=struct('inputs',validate_compensator_configuration,'realizations',validate_alpha_realization);
    summary.proofFailures=proof_failures(out,f.cfg,prior,c.c,l.linear(k));
    summary.proofIntegrity=proof_integrity(out,prior,c.c,l.linear(k));
    portable.write_json(fullfile(out,'maintenance.json'),summary);
    clear dataScope scope
end

function results=proof_failures(out,base,prior,c,linear)
    [flat,cfg]=experiment.configuration(base);
    flat=prior.spec;
    cfg.storage.cacheRoot=fullfile(out,'faults');
    generation=0;
    verification=0;
    kind='GENERATION';
    deps=struct('generate',@generate,'verify',@verify,'match',@match);
    a=call(cfg);
    b=call(cfg);
    assert(strcmp(a.status,'CERTIFICATE_FAILED')&&strcmp(b.cache,'CACHED_FAILURE')&&generation==1&&verification==0);
    alternate=flat;
    flat.duration=flat.delta;
    flat.initialConditions=flat.initialConditions(:,1);
    reused=call(cfg);
    assert(strcmp(reused.cache,'CACHED_FAILURE')&&generation==1);
    flat=alternate;
    forced=cfg;
    forced.certificate.mode='FORCE';
    kind='VERIFY';
    v=call(forced);
    vHit=call(cfg);
    assert(strcmp(v.status,'VERIFICATION_FAILED')&&strcmp(vHit.cache,'CACHED_FAILURE')&&generation==2&&verification==1);
    assert(isempty(fieldnames(v.guarantees))&&isempty(v.physicalRadius)&&isfile(fullfile(v.folder,'candidate.mat')));
    assert(isfile(fullfile(a.attemptFolder,'receipt.mat'))&&isfile(fullfile(v.attemptFolder,'receipt.mat')));
    changed=cfg;
    changed.certificate.maximumDimension=511;
    kind='TRANSIENT';
    x=call(changed);
    y=call(changed);
    assert(strcmp(x.status,'EXECUTION_ERROR')&&strcmp(y.status,'EXECUTION_ERROR')&&generation==4);
    kind='INTERRUPTED';
    z=call(changed);
    assert(strcmp(z.status,'INTERRUPTED')&&generation==5);
    kind='GENERATION';
    m=call(changed);
    h=call(changed);
    assert(strcmp(m.status,'CERTIFICATE_FAILED')&&strcmp(h.cache,'CACHED_FAILURE')&&generation==6&&~strcmp(m.key,a.key));
    append_damage(fullfile(m.folder,'candidate.mat'));
    repair=call(changed);
    assert(strcmp(repair.cache,'COMPUTED')&&generation==7);
    before=certificate_cache.inventory(prior.certificate.verifiedEntry);
    preserved=forced;
    preserved.storage.cacheRoot=base.storage.cacheRoot;
    kind='TRANSIENT';
    deps.readVerified=true;
    fault=call(preserved);
    deps=rmfield(deps,'readVerified');
    assert(strcmp(fault.status,'EXECUTION_ERROR')&&isfolder(fault.priorVerifiedEntry)&& ...
        isequal(before,certificate_cache.inventory(prior.certificate.verifiedEntry)));
    preserved.certificate.mode='AUTO';
    kept=experiment.certificate(c,flat,preserved,linear,out);
    assert(strcmp(kept.cache,'HIT')&&kept.generationCalls==0&&kept.verificationCalls==0);
    incomplete=changed;
    incomplete.certificate.maximumDimension=510;
    first=call(incomplete);
    incompleteRoot=fullfile(incomplete.storage.cacheRoot,'test-proof','history');
    [abandoned,~]=experiment.attempt_start(incompleteRoot,first.key,struct('fixture','no complete receipt'));
    retry=call(incomplete);
    assert(strcmp(retry.cache,'COMPUTED')&&~strcmp(retry.attemptFolder,abandoned));
    results=struct('generationRejected',a,'generationHit',b,'readerRejected',v,'readerHit',vHit, ...
        'transient',x,'interrupted',z,'damagedEvidence',repair,'failureWithPriorVerified',fault, ...
        'priorVerifiedPreserved',kept,'abandonedAttempt',abandoned,'abandonedRetried',retry, ...
        'injectedGeneratorCalls',generation,'injectedReaderCalls',verification);

    function proof=call(options)
        proof=experiment.certificate(c,flat,options,linear,out,deps);
    end
    function [folder,candidate]=generate(~,parent)
        generation=generation+1;
        folder=fullfile(parent,'fixture');
        mkdir(folder);
        marker=kind; %#ok<NASGU>
        save(fullfile(folder,'candidate.mat'),'marker');
        switch kind
            case 'TRANSIENT', error('paperTest:Transient','Injected filesystem or environment error');
            case 'INTERRUPTED', error('MATLAB:OperationTerminatedByUser','Injected interruption');
            case 'GENERATION'
                candidate=struct('status','NOT_ESTABLISHED','identifier','certification:Stored', ...
                    'message','Injected failure of strict represented-matrix bound','firstFailedGate','TEST_FIXTURE');
            otherwise
                candidate=struct('status','FULL_POSITIVE_RADIUS_REAL_SOURCE_CERTIFICATE');
        end
    end
    function review=verify(folder,~)
        verification=verification+1;
        review=struct('passed',false,'fixture',true);
        save(fullfile(folder,'review_fixture.mat'),'review');
    end
    function match(~,~,~)
        % This fixture never enters the real verified register.
    end
end

function results=proof_integrity(out,prior,c,linear)
    p=prior.certificate;
    cfg=prior.spec;
    id=certificate_cache.identity(c,cfg,linear.record.J);
    cache=fullfile(out,'n');
    mkdir(cache);
    scoped=portable.data_scope(cache); %#ok<NASGU>
    manifest=jsondecode(fileread(fullfile(p.verifiedEntry,'manifest.json')));
    e=certificate_cache.register(cache,p.folder,c,cfg,linear.record.J,id,manifest.provenance);
    results=validate_proof_integrity(cache,e,c,cfg,linear.record.J);
    wrong=cfg;
    wrong.physical.m=cfg.physical.m*1.01;
    rejected=false;
    try
        paper_demonstration_proof.verify_certificate(p.folder,wrong);
    catch err
        rejected=strcmp(err.identifier,'certificate:WrongConfiguration');
    end
    assert(rejected);
    results.readerWrongConfigurationRejected=true;
end

function append_damage(file)
    fid=fopen(file,'a');
    assert(fid>=0);
    cleaner=onCleanup(@()fclose(fid)); %#ok<NASGU>
    fwrite(fid,'intentional cache corruption fixture','char');
end
