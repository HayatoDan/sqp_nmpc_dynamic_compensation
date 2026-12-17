function [flat,cfg]=configuration(input,callerFolder)
    if nargin<2, callerFolder=pwd; end
    assert(isstruct(input)&&isscalar(input),'experiment:Configuration','Configuration must be a scalar struct');
    assert(isfield(input,'experimentName'),'experiment:Name','Specify cfg.experimentName');
    experimentName=validate_name(input.experimentName);
    assert(~isempty(experimentName),'experiment:Name','Experiment name must not be empty');

    flat=rmfield(input,'experimentName');
    entries=input.compensators;
    assert(isstruct(entries)&&isvector(entries)&&~isempty(entries)&& ...
        all(isfield(entries,{'name','mode','kind'})), ...
        'experiment:Compensators','Specify a nonempty compensator array with name, mode and kind');
    flat=rmfield(flat,'compensators');
    names={'certificate','analysis','figures','storage'};
    extensions=struct;
    for name=names
        if isfield(flat,name{1})
            extensions.(name{1})=flat.(name{1});
            flat=rmfield(flat,name{1});
        end
    end
    defaults=defaults_for_run();
    ext=experiment.merge_options(defaults,extensions);
    validate_configuration(flat);
    for k=1:numel(entries)
        name=validate_name(entries(k).name);
        assert(~isempty(name),'experiment:Name','Compensator name must not be empty');
        entries(k).name=name;
        entries(k).kind=validatestring(entries(k).kind,{'STATIC','DYNAMIC'});
        entries(k).mode=validatestring(entries(k).mode,{'MANUAL','AUTO','DERIVED'});
        if strcmp(entries(k).mode,'AUTO')
            options=entries(k).auto;
            options.cacheMode=validatestring(options.cacheMode,{'AUTO','FORCE'});
            entries(k).auto=options;
            if strcmp(entries(k).kind,'STATIC')
                comp_design.check_static_options(experiment.search_options(options,'STATIC'));
            else
                comp_design.check_options(experiment.search_options(options));
            end
        elseif strcmp(entries(k).mode,'DERIVED')
            assert(strcmp(entries(k).kind,'STATIC')&&isfield(entries(k),'derived'), ...
                'experiment:DerivedKind','DERIVED requires a STATIC entry and a derived specification');
            d=entries(k).derived;
            assert(isstruct(d)&&isscalar(d)&&all(isfield(d,{'source','method'})), ...
                'experiment:DerivedFields','Specify derived.source and derived.method');
            d.source=validate_name(d.source);
            d.method=validatestring(d.method,{'HIGH_FREQUENCY'});
            entries(k).derived=d;
        else
            namesAlpha={'alphaA','alphaB','alphaC','alphaD'};
            if strcmp(entries(k).kind,'STATIC'), namesAlpha=namesAlpha(end); end
            values=zeros(1,numel(namesAlpha));
            for j=1:numel(namesAlpha)
                field=namesAlpha{j};
                assert(isfield(entries(k).alpha,field),'experiment:ManualCoefficients','Missing %s for %s',field,name);
                value=entries(k).alpha.(field);
                validateattributes(value,{'double'},{'scalar','real','finite'},name,field);
                values(j)=value;
            end
            nmpc.spec(flat,entries(k).kind,values);
            entries(k).values=values;
        end
    end
    assert(numel(unique(lower(string({entries.name}))))==numel(entries), ...
        'experiment:DuplicateName','Compensator names must be unique ignoring case');
    for k=find(strcmp({entries.mode},'DERIVED'))
        source=find(strcmpi({entries.name},entries(k).derived.source));
        assert(isscalar(source)&&source~=k&&strcmp(entries(source).kind,'DYNAMIC'), ...
            'experiment:DerivedSource','%s must reference a DYNAMIC entry',entries(k).name);
        entries(k).derived.sourceIndex=source;
    end
    ext.certificate.mode=validatestring(ext.certificate.mode,{'AUTO','FORCE','OFF'});
    validateattributes(ext.certificate.schurMargin,{'double'},{'scalar','real','finite','nonnegative','<',1});
    validateattributes(ext.certificate.maximumDimension,{'double'},{'scalar','integer','positive','<=',512});
    experiment.analysis_options(defaults.analysis,ext.analysis);
    experiment.figure_options(defaults.figures,flat.plot,ext.figures);
    for name={'resultRoot','cacheRoot'}
        ext.storage.(name{1})=portable.explicit_path(ext.storage.(name{1}),callerFolder);
    end
    cfg=flat;
    cfg.experimentName=experimentName;
    cfg.compensators=entries;
    for name=names
        cfg.(name{1})=ext.(name{1});
    end
end

function name=validate_name(name)
    if isstring(name)&&isscalar(name)&&~ismissing(name), name=char(name); end
    assert(ischar(name)&&(isrow(name)||isequal(size(name),[0,0])), ...
        'experiment:Name','Expected an experiment name or an empty string');
    if isempty(name), return; end
    valid=strcmp(regexp(name,'^[A-Za-z0-9][A-Za-z0-9_-]{0,39}$','match','once'),name);
    reserved=~isempty(regexpi(name,'^(CON|PRN|AUX|NUL|COM[0-9]|LPT[0-9])$','once'));
    assert(valid&&~reserved,'experiment:Name','Invalid experiment directory name: %s',name);
end

function cfg=defaults_for_run()
    root=portable.root;
    cfg.certificate=struct('mode','AUTO','schurMargin',0,'maximumDimension',512);
    cfg.analysis=struct('LinearComparisonSeconds',.2,'SettlingStateNorm',1e-3, ...
        'FitStart',.5,'PeakFloorRad',1e-9,'MinPeaks',3,'MaxPeriodCV',.03, ...
        'MaxLogRMS',.06,'MaxFrequencyCrossError',.02,'MaxRateCrossError',.15);
    cfg.figures=struct('types',{{'physical','errors','sum','spectrum','bode','contours', ...
        'linear','sweep','modes','envelope'}},'scenarios',[],'designs',{{}},'timeWindow',[]);
    cfg.storage=struct('resultRoot',fullfile(root,'outputs','results'),'cacheRoot',fullfile(root,'cache'));

end
