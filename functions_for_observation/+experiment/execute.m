function result=execute(folder,input,flat,cfg,proofDependencies)
    % Optional internal dependency injection shares this exact orchestration
    % with the proof-failure tests. The public entry always uses real proof code.
    dependencies={};
    if nargin==5, dependencies={proofDependencies}; end

    scope=portable.data_scope(folder); %#ok<NASGU>
    log=portable.diary_scope(fullfile(folder,'console.log')); %#ok<NASGU>

    configurationFile=fullfile(portable.root,'configuration.m');
    snapshot='configuration_source.txt';
    [ok,message]=copyfile(configurationFile,fullfile(folder,snapshot));
    assert(ok,'experiment:ConfigurationSnapshot','%s',message);
    configurationSource=struct('path','configuration.m','snapshot',snapshot, ...
        'sha256',portable.hash_file(fullfile(folder,snapshot)));
    save(fullfile(folder,'configuration.mat'),'input','cfg','configurationSource','-v7');

    t=tic;
    environment=experiment.environment_identity;
    source=portable.source_info;
    [gitStatus,head]=system(sprintf('git -C "%s" rev-parse HEAD',portable.root));
    if gitStatus~=0, head=''; end
    manifest=struct('schema','named-alpha-experiment-v2','startedUTC',experiment.utc, ...
        'status','RESOLVING_COMPENSATOR','experimentName',cfg.experimentName, ...
        'resultDir',folder,'configurationSource',configurationSource,'gitHead',strtrim(head),'environment',environment, ...
        'design',struct,'linear',struct([]),'simulation',struct([]),'certificate',struct,'timings',struct);
    checkpoint;

    contextTimer=tic;
    [entries,c]=experiment.resolve(flat,cfg);
    manifest.timings.resolution=toc(contextTimer);
    save(fullfile(folder,'compensator_design.mat'),'entries','-v7');
    save(fullfile(folder,'resolved_configuration.mat'),'flat','entries','-v7');
    manifest.design=rmfield(entries,{'search','design','spec'});
    manifest.status='LINEAR_ASSESSMENT';
    checkpoint;

    linear=experiment.linear_analysis(c,flat,entries);
    save(fullfile(folder,'linear_analysis.mat'),'linear','-v7');
    save(fullfile(folder,'context.mat'),'c','source','-v7');
    manifest.linear=rmfield(linear,{'record','matrix','transform','realization','modes','nearEigenvalues','lambda','frequency'});
    manifest.status='SIMULATING';
    checkpoint;

    [cases,caseIDs,simulationSeconds]=experiment.simulate(folder,c,flat,entries);
    manifest.simulation=cases;
    manifest.timings.simulation=simulationSeconds;
    manifest.status='CERTIFICATE';

    certificate=repmat(struct('name','','receipt',struct('status','PENDING_OR_INTERRUPTED')),1,numel(entries));
    for k=1:numel(entries), certificate(k).name=entries(k).name; end
    result=assemble_result;
    save(fullfile(folder,'result.mat'),'result','-v7');
    checkpoint;

    keys=cell(1,numel(entries));
    for k=1:numel(entries)
        spec=entries(k).spec;
        try
            prior=[];
            if ~strcmp(cfg.certificate.mode,'OFF')&&~isempty(spec)&&strcmp(linear(k).status,'COMPLETE')
                keys{k}=nmpc.key(spec);
                prior=find(strcmp(keys(1:k-1),keys{k}),1);
            end
            if isempty(prior)
                receipt=experiment.certificate(c,spec,cfg,linear(k),folder,dependencies{:});
            else
                receipt=certificate(prior).receipt;
                receipt.cache='SHARED_IN_RUN';
                receipt.generationCalls=0;
                receipt.verificationCalls=0;
            end
        catch err
            receipt=struct('status','EXECUTION_ERROR','cache','UNAVAILABLE','physicalRadius',[], ...
                'error',experiment.error_info(err),'reason',err.message);
            if experiment.is_interruption(err), receipt.status='INTERRUPTED'; end
        end
        certificate(k).receipt=receipt;
        fprintf('Certificate (%s): %s / %s\n',entries(k).name,receipt.cache,receipt.status);
        result=assemble_result;
        save(fullfile(folder,'result.mat'),'result','-v7');
    end

    portable.write_json(fullfile(folder,'certificate_summary.json'),certificate);
    manifest.certificate=certificate;
    manifest.status='COMPLETE';
    manifest.timings.total=toc(t);
    manifest.completedUTC=experiment.utc;
    result=assemble_result;
    save(fullfile(folder,'result.mat'),'result','-v7');
    checkpoint;
    fprintf('Results saved: %s\n',folder);

    function checkpoint
        portable.write_json(fullfile(folder,'manifest.json'),manifest);
    end

    function saved=assemble_result
        saved=struct('schema',manifest.schema,'configuration',flat,'caseIDs',{caseIDs}, ...
            'cases',cases,'certificate',certificate,'manifest',manifest);
    end
end
