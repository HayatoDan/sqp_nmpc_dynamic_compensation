function [analysisDir,analysis]=analyze_experiment(resultDir,options)
    % Reanalyze stored experimental values, including saved QP diagnostics.
    if nargin<2, options=struct; end
    [env,callerFolder]=paper_demonstration_proof.environment; %#ok<NASGU>

    if nargin<1||isempty(resultDir)||isequal(resultDir,"")
        resultDir=experiment.choose_folder('解析する実験フォルダー (experiment_*) を選択');
        if isequal(resultDir,0)
            analysisDir='';
            analysis=struct('status','CANCELLED','cancelled',true);
            return;
        end
    end

    [analysisDir,analysis]=read_saved(resultDir,options,callerFolder);
end

function [analysisDir,analysis]=read_saved(resultDir,options,callerFolder)
    resultDir=portable.explicit_path(resultDir,callerFolder);
    experiment.require_saved_run(resultDir,{'result.mat','configuration.mat','linear_analysis.mat','context.mat'});
    scope=portable.data_scope(resultDir); %#ok<NASGU>

    setup=load(fullfile(resultDir,'configuration.mat'),'cfg');
    o=experiment.analysis_options(setup.cfg.analysis,options);

    analysisDir=timestamped_output_folder(resultDir,'analysis');
    analysis=experiment.analyze(resultDir,analysisDir,setup.cfg,o);
end
