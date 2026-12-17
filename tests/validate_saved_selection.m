function summary=validate_saved_selection(run,other,legacy)
    % Inputs are disposable saved runs with no analysis at entry.
    testRoot=fileparts(mfilename('fullpath'));
    originalPath=path;
    originalFolder=pwd;
    cleanup=onCleanup(@()restore(originalPath,originalFolder)); %#ok<NASGU>
    addpath(fullfile(testRoot,'folder_dialog_stub'),'-begin');
    expectedPath=path;
    original={run,other,legacy};
    hashes=cellfun(@mat_hashes,original,'UniformOutput',false);
    before=outputs(run);
    rows=struct('label',{},'dialogStarts',{},'calls',{});

    invoke('no_analysis',{},@()plot_experiment(run),'experiment:NoSavedAnalysis',false);
    invoke('analyze_cancel',{0},@cancel_analysis,'',false);
    invoke('plot_result_cancel',{0},@()plot_experiment(),' ',false);
    invoke('invalid_result',{fileparts(run)},@()analyze_experiment(),'experiment:SavedRunFolder',false);
    assert(isequal(before,outputs(run)));

    [first,firstRequests]=invoke('interactive_analysis',{run},@()analyze_experiment(),' ',true);
    root=fileparts(testRoot);
    start=fullfile(root,'outputs','results');
    while ~isfolder(start), start=fileparts(start); end
    assert(strcmp(firstRequests{1}.start,start));
    [figures,~]=invoke('one_analysis',{run},@()plot_experiment(),' ',false);
    check_choice(figures,first);
    options=struct('types',{{'physical'}},'style',struct('formats',{{'png'}}));
    second=invoke('explicit_analysis',{},@()analyze_experiment(run,struct('FitStart',.75)),' ',true);
    assert(~strcmp(first,second));
    oldAnalysis=invoke('legacy_interactive',{legacy},@()analyze_experiment("",struct),' ',true);
    differentAnalysis=invoke('custom_root_analysis',{other},@()analyze_experiment(),' ',true);
    assert(strcmp(fileparts(oldAnalysis),legacy)&&strcmp(fileparts(differentAnalysis),other));
    before=outputs(run);
    invoke('analysis_cancel',{run,0},@()plot_experiment(),' ',false);
    invoke('invalid_analysis',{run,run},@()plot_experiment(),'experiment:SavedAnalysisFolder',false);
    invoke('different_experiment',{run,differentAnalysis},@()plot_experiment(),'experiment:AnalysisIdentity',false);
    invoke('analysis_as_result',{first},@()analyze_experiment(),'experiment:SavedRunFolder',false);
    assert(isequal(before,outputs(run)));

    analysisHash={hash_file(fullfile(first,'response_analysis.mat')),hash_file(fullfile(second,'response_analysis.mat'))};
    [figures,requests]=invoke('older_analysis',{run,first},@()plot_experiment(),' ',false);
    assert(strcmp(requests{2}.start,run));
    check_choice(figures,first);
    figures=invoke('result_only',{second},@()plot_experiment(relative(run)),' ',false);
    check_choice(figures,second);
    figures=invoke('explicit_pair',{},@()plot_experiment(relative(run),relative(first)),' ',false);
    check_choice(figures,first);
    figures=invoke('explicit_options',{},@()plot_experiment(run,second,options),' ',false);
    check_choice(figures,second);
    figures=invoke('legacy_plot',{legacy},@()plot_experiment(),' ',false);
    check_choice(figures,oldAnalysis);
    figures=invoke('empty_analysis',{first},@()plot_experiment(run,"",options),' ',false);
    check_choice(figures,first);
    assert(isequal(analysisHash,{hash_file(fullfile(first,'response_analysis.mat')),hash_file(fullfile(second,'response_analysis.mat'))}));
    assert(isequal(hashes,cellfun(@mat_hashes,original,'UniformOutput',false)));
    summary=struct('passed',true,'dialogDouble',true,'cases',rows,'originalMATUnchanged',true, ...
        'firstAnalysis',first,'secondAnalysis',second,'sampleFigures',figures);

    function [value,requests]=invoke(label,responses,action,expected,analyzes)
        setappdata(0,'paper_dialog_fixture',struct('responses',{responses},'requests',{{}}));
        profile clear;
        profile on;
        profileScope=onCleanup(@()profile('off')); %#ok<NASGU>
        value='';
        if strcmp(expected,'experiment:NoSavedAnalysis')
            lastwarn('');
            value=action();
            [~,id]=lastwarn;
            assert(strcmp(id,expected));
        elseif strlength(strtrim(expected))>0
            raised=false;
            try
                action();
            catch err
                if ~strcmp(err.identifier,expected), rethrow(err); end
                raised=true;
            end
            assert(raised,'paperTest:ExpectedError','%s',label);
        else
            value=action();
        end
        profile off;
        p=profile('info');
        calls=measure(p);
        assert(all(calls(1:7)==0)&&calls(8)==double(analyzes),'paperTest:UnexpectedWork','%s',label);
        assert(strcmp(path,expectedPath)&&strcmp(pwd,originalFolder),'paperTest:Restore','%s',label);
        state=getappdata(0,'paper_dialog_fixture');
        assert(isempty(state.responses));
        requests=state.requests;
        rows(end+1)=struct('label',label,'dialogStarts',{cellfun(@(q)q.start,requests,'UniformOutput',false)},'calls',calls);
        if contains(label,'cancel')||strcmp(label,'no_analysis'), assert(isempty(value)); end
    end

    function rel=relative(folder)
        assert(startsWith(folder,[originalFolder,filesep]));
        rel=folder(numel(originalFolder)+2:end);
    end
end

function folder=cancel_analysis()
    [folder,status]=analyze_experiment();
    assert(strcmp(status.status,'CANCELLED')&&status.cancelled);
end

function names=outputs(folder)
    analyses=dir(fullfile(folder,'analysis_*'));
    figures=dir(fullfile(folder,'figures_*'));
    names=sort([{analyses.name},{figures.name}]);
end

function check_choice(figures,analysis)
    m=jsondecode(fileread(fullfile(figures,'figure_manifest.json')));
    assert(strcmp(m.analysisDir,analysis)&&isfile(fullfile(figures,'P01_physical.png')));
end

function hashes=mat_hashes(folder)
    files=[dir(fullfile(folder,'*.mat'));dir(fullfile(folder,'cases','*.mat'))];
    hashes=arrayfun(@(f)hash_file(fullfile(f.folder,f.name)),files,'UniformOutput',false);
end

function h=hash_file(file)
    f=fopen(file,'rb');
    assert(f>=0);
    cleanup=onCleanup(@()fclose(f)); %#ok<NASGU>
    md=java.security.MessageDigest.getInstance('SHA-256');
    md.update(fread(f,Inf,'*int8'));
    h=lower(reshape(dec2hex(typecast(md.digest(),'uint8'),2).',1,[]));
end

function counts=measure(profile)
    rows=profile.FunctionTable;
    files=string(strrep({rows.FileName},'\','/'));
    methods=regexprep(string({rows.FunctionName}),'^.*\.','');
    suffix=["/+comp_design/search.m","/run_certificate.m","/verify_certificate.m","/+monitor/simulate.m", ...
        "/+monitor/reference.m","/+nmpc/solve.m","/+nmpc/assemble.m","/+experiment/analyze.m"];
    names=["search","run_certificate","verify_certificate","simulate","reference","solve","assemble","analyze"];
    counts=arrayfun(@(k)sum([rows(endsWith(files,suffix(k))&methods==names(k)).NumCalls]),1:numel(names));
end

function restore(previous,folder)
    if isappdata(0,'paper_dialog_fixture'), rmappdata(0,'paper_dialog_fixture'); end
    path(previous);
    cd(folder);
end
