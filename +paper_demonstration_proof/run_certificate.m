function [folder,certificate]=run_certificate(cfg,outputParent)
    %RUN_CERTIFICATE 新しいcanonical sourceから全証明を生成。旧JSONを入力にしない。
    [scope,callerFolder]=paper_demonstration_proof.environment; %#ok<ASGLU>
    if nargin<1
        entries=resolve_compensator(configuration);
        eligible=find(arrayfun(@(entry)~isempty(entry.spec)&&strcmp(entry.spec.kind,'DYNAMIC'),entries));
        assert(isscalar(eligible),'certification:DesignScope','Specify a resolved realization when there is no unique dynamic entry');
        cfg=entries(eligible).spec;
    end

    cfg=nmpc.spec(nmpc.base_config(cfg),cfg.kind,cfg.alpha);

    if nargin<2||isempty(outputParent)
        folder=portable.new_directory('outputs','certificate');
    else
        assert(isempty(regexp(char(outputParent),'(^|[\\/])\.\.([\\/]|$)','once')),'portable:Path','Parent traversal is not allowed');
        outputParent=portable.explicit_path(outputParent,callerFolder);
        if ~isfolder(outputParent)
            mkdir(outputParent);
        end
        folder=fullfile(outputParent,['certificate_',char(java.util.UUID.randomUUID)]);
        assert(~isfolder(folder),'portable:Overwrite','Proof directory already exists');
        mkdir(folder);
    end

    certificate=generate(folder,cfg);
end

function certificate=generate(folder,cfg)
    % Release data and diary scopes before restoring the caller's MATLAB path.
    dataScope=portable.data_scope(folder); %#ok<NASGU>
    guard=portable.diary_scope(portable.guard(fullfile(folder,'console.log'),'diary')); %#ok<NASGU>
    stage='CONTEXT_AND_CURRENT_SPECTRUM';
    try
        stage='SUPPORTED_CERTIFICATE_DESIGN';
        assert(strcmp(cfg.kind,'DYNAMIC'),'certification:DesignScope','Proof requires a dynamic realization');
        portable.require_symbolic;
        alpha=certification.f(cfg.alpha);
        assert(isAlways(alpha(2)*alpha(3)<0)&&isAlways(alpha(1)*alpha(4)+alpha(2)*alpha(3)>0), ...
            'certification:DesignScope','Proof requires positive DC gain below direct gain');
        stage='CONTEXT_AND_CURRENT_SPECTRUM';
        c=nmpc.context(nmpc.base_config(cfg));
        s=cfg;
        audit=cfg;
        audit.fullValidation=false;
        record=paper.spectrum(c,s,audit);
        portable.save_mat(fullfile(folder,'current_jacobian.mat'),struct('record',record,'cfg',cfg));
        if ~strcmp(record.summary.classification,'SCHUR_NUMERICAL')
            certificate=struct('status','NOT_ESTABLISHED_NON_SCHUR_OR_INCONCLUSIVE','configuration',cfg,'modelID',nmpc.key(s),'spectrum',record.summary,'firstFailedGate',stage);
            portable.write_json(fullfile(folder,'certificate.json'),certificate);
            return;
        end
        assert(size(record.J,1)<=512,'certification:Resource','Exact certificate dimension exceeds declared512-state resource limit');
        stage='FRESH_SOURCE_AND_WITNESS';
        candidate=certification.candidate(c,s);
        candidate.modelID=nmpc.key(s);
        portable.save_mat(fullfile(folder,'candidate.mat'),struct('candidate',candidate));
        stage='EXACT_RESIDUAL_CENTERS';
        centers=certification.centers(candidate,folder);
        exact=certification.origin(candidate.cfg,candidate.Hobjective,candidate.G);
        stage='LOCAL_KKT_AND_STRICT_STORED_INEQUALITY';
        local=certification.local_bounds(candidate,exact,centers.S);
        stored=certification.stored_bounds(candidate);
        stage='TRUE_SOURCE_JACOBIAN_BRIDGE';
        bridge=certification.bridge(candidate,local,exact,centers);
        stage='ALL_FIXED_STAGES_COMMON_DOMAINS_AND_REMAINDER';
        joint=certification.domains(candidate,local,sym(1),false);
        full=certification.domains(candidate,local,local.Lstar+1,true);
        stage='NONLINEAR_INVARIANCE_AND_INTERSAMPLE';
        certificate=certification.finish(candidate,local,stored,bridge,joint,full);
        evidence=struct('candidate',candidate,'centers',centers,'local',local,'stored',stored,'bridge',bridge, ...
            'joint',joint,'full',full,'certificate',certificate,'configuration',cfg);
        portable.save_mat(fullfile(folder,'proof_evidence.mat'),struct('evidence',evidence));
        for name={'local','stored','bridge','joint','full','certificate'}
            portable.write_json(fullfile(folder,[name{1},'.json']),certification.json_bounds(evidence.(name{1})));
        end
        fprintf('Fresh canonical source proof:%s\n',certificate.status);
    catch err
        failure=struct('status','NOT_ESTABLISHED','configuration',cfg,'firstFailedGate',stage,'identifier',err.identifier,'message',err.message,'stack',err.stack);
        portable.write_json(fullfile(folder,'failed_attempt.json'),failure);
        certificate=failure;
        portable.write_json(fullfile(folder,'certificate.json'),failure);
    end
end
