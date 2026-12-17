function [entries,c]=resolve(flat,cfg)
    c=nmpc.context(flat);
    items=cfg.compensators;
    blank=struct('name','','kind','','mode','','cache','BYPASSED','key','','attemptFolder','', ...
        'status','MANUAL','spec',[],'alpha',struct,'search',[],'design',[],'error',struct, ...
        'derived',struct,'optimizerCalls',0,'elapsedSeconds',0,'reason','');
    entries=repmat(blank,1,numel(items));
    groups=cell(1,numel(items));
    auto=strcmp({items.mode},'AUTO');
    static=strcmp({items.kind},'STATIC')&auto;
    derived=strcmp({items.mode},'DERIVED');
    order=[find(static),find(~static&~derived),find(derived)];
    for k=order
        item=items(k);
        d=blank;
        d.name=item.name;
        d.kind=item.kind;
        d.mode=item.mode;
        if strcmp(item.mode,'MANUAL')
            d.spec=nmpc.spec(flat,item.kind,item.values);
            fields={'alphaA','alphaB','alphaC','alphaD'};
            if strcmp(item.kind,'STATIC'), fields=fields(end); end
            d.alpha=cell2struct(num2cell(item.values),fields,2);
        elseif strcmp(item.mode,'DERIVED')
            source=entries(item.derived.sourceIndex);
            d.derived=struct('source',source.name,'method',item.derived.method, ...
                'sourceAlpha',source.alpha,'sourceDesignKey',source.key,'gain',[]);
            d.status='DEPENDENCY_FAILED';
            if isempty(source.spec)
                d.reason=['Source realization unavailable: ',source.status];
            else
                gain=source.alpha.alphaD;
                d.spec=nmpc.spec(flat,'STATIC',gain);
                d.alpha=struct('alphaD',gain);
                d.derived.gain=gain;
                d.status='DERIVED';
            end
        else
            o=experiment.search_options(item.auto,item.kind);
            group=struct('kind',item.kind,'options',o);
            duplicate=find(cellfun(@(g)isequal(g,group),groups),1);
            if isempty(duplicate)
                % The first member runs FORCE if any member of this group requests it.
                a=item.auto;
                for j=k:numel(items)
                    if strcmp(items(j).mode,'AUTO')&&strcmp(items(j).kind,item.kind)&& ...
                            strcmp(items(j).auto.cacheMode,'FORCE')&&isequal(experiment.search_options(items(j).auto,item.kind),o)
                        a.cacheMode='FORCE';
                    end
                end
                staticReference=[];
                if strcmp(item.kind,'DYNAMIC')
                    staticReference=comp_design.static_reference(entries(static),o);
                end
                d=run_auto(flat,cfg,c,d,a,o,staticReference);
                groups{k}=group;
            else
                d=entries(duplicate);
                d.name=item.name;
                d.cache='SHARED_IN_RUN';
                d.optimizerCalls=0;
                d.elapsedSeconds=0;
            end
        end
        entries(k)=d;
    end
end

function d=run_auto(flat,cfg,c,d,a,o,staticReference)
    timer=tic;
    identity=experiment.design_identity(flat,d.kind,o,staticReference);
    d.key=certificate_cache.digest(identity);
    root=fullfile(cfg.storage.cacheRoot,'design');
    if strcmp(a.cacheMode,'AUTO')
        [hit,d.reason]=experiment.attempt_lookup(root,d.key,identity);
        if ~isempty(hit)
            d=apply(flat,d,hit);
            d.cache='HIT';
            d.elapsedSeconds=toc(timer);
            return;
        end
    end
    [folder,~]=experiment.attempt_start(root,d.key,identity);
    attempt=tic;
    record=struct('key',d.key,'identity',identity,'attemptFolder',folder,'priority',0,'reusable',false, ...
        'status','EXECUTION_ERROR','search',[],'design',[],'manual',struct,'error',struct);
    sourceCfg=flat;
    sourceCfg.fullValidation=false; % The experiment's fresh numerical assessment uses its own setting.
    save(fullfile(folder,'configuration.mat'),'sourceCfg','o','-v7');
    d.optimizerCalls=1;
    try
        if strcmp(d.kind,'STATIC')
            record.search=comp_design.static_search(sourceCfg,o,folder,c);
            opt=nmpc.spec(sourceCfg,'STATIC',record.search.alpha);
            record.design=struct('optimal',paper.spectrum(c,opt,sourceCfg));
            assert(abs(record.design.optimal.summary.radius-record.search.rho)<=1e-8, ...
                'compDesign:StaticVerification','Selected static map disagrees with the search objective');
            record.manual=struct('alphaD',opt.alpha);
        else
            record.search=comp_design.search(sourceCfg,o,folder,c,staticReference);
            opt=nmpc.spec(sourceCfg,'DYNAMIC',record.search.coefficients);
            record.design=comp_design.verify_design(sourceCfg,opt,c,record.search);
            fields={'alphaA','alphaB','alphaC','alphaD'};
            record.manual=cell2struct(num2cell(opt.alpha),fields,2);
        end
        record.status='NO_STABLE_CANDIDATE';
        if strcmp(record.design.optimal.summary.classification,'SCHUR_NUMERICAL')
            record.status='STABLE_CANDIDATE_FOUND';
            record.priority=1;
        end
        record.reusable=known_evaluations(record.search);
    catch err
        record.error=experiment.error_info(err);
        if strcmp(err.identifier,'compDesign:NoCandidate')
            saved=load(fullfile(folder,'optimization_history.mat'),'search');
            record.search=saved.search;
            record.status='NO_CANDIDATE';
            record.reusable=known_evaluations(record.search);
        elseif experiment.is_interruption(err)
            record.status='INTERRUPTED';
        end
    end
    record.elapsedSeconds=toc(attempt);
    experiment.attempt_finish(folder,record);
    d=apply(flat,d,record);
    d.cache='COMPUTED';
    d.elapsedSeconds=toc(timer);
end

function yes=known_evaluations(search)
    issue=search.history.issue;
    yes=all(issue==""|startsWith(issue,"Unresolved numerical spectrum:")| ...
        startsWith(issue,"compDesign:NonfiniteMap:")|startsWith(issue,"compDesign:NonfiniteSpectrum:"));
end

function d=apply(flat,d,record)
    d.status=record.status;
    d.attemptFolder=record.attemptFolder;
    d.search=record.search;
    d.design=record.design;
    d.alpha=record.manual;
    d.error=record.error;
    if ~isempty(fieldnames(record.manual))
        d.spec=nmpc.spec(flat,d.kind,cell2mat(struct2cell(record.manual)).');
    end
end
