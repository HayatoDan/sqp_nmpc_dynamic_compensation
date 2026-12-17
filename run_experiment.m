function [resultDir,result]=run_experiment(cfg)
    % Run and save a configuration-driven experiment. Analysis is separate.
    [env,callerFolder]=paper_demonstration_proof.environment; %#ok<ASGLU>
    if nargin==0
        cfg=configuration;
    end

    [flat,public]=experiment.configuration(cfg,callerFolder);

    parent=fullfile(public.storage.resultRoot,public.experimentName);
    canonical=portable.explicit_path(parent);
    same=strcmp(canonical,parent)||(ispc&&strcmpi(canonical,parent));
    assert(same,'experiment:Name','Experiment group must resolve inside the result root');
    
    resultDir=timestamped_output_folder(parent,'experiment');
    result=experiment.execute(resultDir,cfg,flat,public);
end
