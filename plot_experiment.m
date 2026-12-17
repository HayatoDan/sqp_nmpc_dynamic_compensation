function figuresDir=plot_experiment(resultDir,analysisDir,options)
    % Export plots from saved results and analysis. Never runs analysis.
    if nargin<2, analysisDir=''; end
    if nargin<3, options=struct; end
    [env,callerFolder]=paper_demonstration_proof.environment; %#ok<NASGU>

    figuresDir='';
    if nargin<1||isempty(resultDir)||isequal(resultDir,"")
        resultDir=experiment.choose_folder('描画する実験フォルダー (experiment_*) を選択');
        if isequal(resultDir,0), return; end
    end

    resultDir=portable.explicit_path(resultDir,callerFolder);
    experiment.require_saved_run(resultDir,{'result.mat','compensator_design.mat'});

    if isempty(analysisDir)||isequal(analysisDir,"")
        analysisDir=choose_analysis(resultDir);
        if isequal(analysisDir,0), return; end
    end

    analysisDir=portable.explicit_path(analysisDir,callerFolder);
    figuresDir=render_saved(resultDir,analysisDir,options);
end

function folder=choose_analysis(resultDir)
    entries=dir(fullfile(resultDir,'analysis_*'));
    entries=entries([entries.isdir]);
    folders=fullfile({entries.folder},{entries.name});
    folders=folders(cellfun(@(p)isfile(fullfile(p,'response_analysis.mat')),folders));

    if isempty(folders)
        warning('experiment:NoSavedAnalysis','Run analyze_experiment first to create a saved analysis for this experiment.');
        folder=0;
    elseif isscalar(folders)
        folder=folders{1};
    else
        folder=experiment.choose_folder('対応する保存済み解析フォルダー (analysis_*) を選択',resultDir);
    end
end

function figuresDir=render_saved(resultDir,analysisDir,options)
    scope=portable.data_scope(resultDir); %#ok<NASGU>
    analysisFile=fullfile(analysisDir,'response_analysis.mat');
    assert(isfile(analysisFile),'experiment:SavedAnalysisFolder', ...
        'Select an analysis_* folder containing response_analysis.mat: %s',analysisDir);

    data=load(analysisFile,'a');
    assert(isfield(data,'a')&&isstruct(data.a)&&isscalar(data.a)&& ...
        all(isfield(data.a,{'schema','experimentSHA256'})), ...
        'experiment:AnalysisIdentity','Invalid saved analysis data');
    a=data.a;
    assert(ismember(a.schema,{'configurable-analysis-v1','named-alpha-analysis-v2'})&& ...
        strcmp(a.experimentSHA256,portable.hash_file(fullfile(resultDir,'result.mat'))), ...
        'experiment:AnalysisIdentity','Analysis was not made from this saved experiment');

    d=load(fullfile(resultDir,'compensator_design.mat'));
    if isfield(d,'entries')
        entries=d.entries;
    else
        saved=load(fullfile(resultDir,'result.mat'),'result');
        [~,a.linear,entries]=saved_compat.legacy(saved.result,a.linear,d.d);
        a=saved_compat.analysis_layout(a);
    end

    [o,style]=experiment.figure_options(a.config.figures,a.config.plot,options);
    figuresDir=timestamped_output_folder(resultDir,'figures');
    experiment.figures(figuresDir,a,entries,o,style,analysisDir);
end
