function search=static_search(cfg,o,folder,c)
    % Screen the complete delayed map on two grids, then refine sampled minima.
    s=nmpc.spec(cfg,'STATIC',1);
    lin=nmpc.linear(c,s,'primary');
    bounds=o.AlphaDBounds;
    lo=log(bounds(1));
    hi=log(bounds(2));
    gains=nan(o.MaxEvaluations,1);
    radii=gains;
    residuals=gains;
    conditions=gains;
    stages=strings(size(gains));
    issues=stages;
    used=0;
    exhausted=false;
    evaluate(bounds(1),"endpoint");
    evaluate(bounds(2),"endpoint");
    if bounds(1)<=1&&bounds(2)>=1, evaluate(1,"unit_gain"); end
    main=sample_grid(o.GridSize,"main");
    check=sample_grid(o.CheckGridSize,"check");
    [~,order]=sort(gains(1:used));
    points=gains(order);
    values=radii(order);
    ranked=values;
    ranked(~isfinite(ranked))=Inf;
    minima=find(isfinite(ranked)&ranked<=[Inf;ranked(1:end-1)]& ...
        ranked<=[ranked(2:end);Inf]&(ranked<[Inf;ranked(1:end-1)]|ranked<[ranked(2:end);Inf]));
    [~,priority]=sort(values(minima));
    selected=minima(priority);
    local=cell(numel(selected),1);
    policy=comp_design.solver_policy('STATIC',o.LogTolerance);
    for j=1:numel(selected)
        k=selected(j);
        left=log(points(max(k-1,1)));
        right=log(points(min(k+1,numel(points))));
        if left>=right, continue; end
        allowance=floor((o.MaxEvaluations-used)/(numel(selected)-j+1));
        local{j}=comp_design.native_local('STATIC',policy,log(points(k)),left,right,[],allowance, ...
            @(x)evaluate(exp(x),"refine"),@evaluation_count);
    end
    local=[local{:}];
    history=table(gains(1:used),radii(1:used),residuals(1:used),conditions(1:used), ...
        stages(1:used),issues(1:used),'VariableNames', ...
        {'gain','rho','eigenResidual','activeEigenCondition','stage','issue'});
    [rho,k]=min(history.rho,[],'omitnan');
    alpha=[];
    if isfinite(rho), alpha=history.gain(k); end
    refined=history.rho(history.stage=="refine");
    search=struct('main',main,'repeat',check,'history',history,'alpha',alpha,'rho',rho, ...
        'selectedEvaluation',k,'options',o,'bestRefinedRho',min([NaN;refined],[],'omitnan'), ...
        'solver','fminbnd','schema','matlab-native-v1','local',local, ...
        'budgetExhausted',exhausted||used>=o.MaxEvaluations,'boundaryCandidate',~isempty(alpha)&&any(alpha==bounds));
    writetable(history,fullfile(folder,'optimization_history.csv'));
    save(fullfile(folder,'optimization_history.mat'),'search','-v7.3');
    assert(~isempty(alpha),'compDesign:NoCandidate','No finite static candidate in the exploration bounds');

    function n=evaluation_count
        n=used;
    end

    function grid=sample_grid(n,stage)
        points=exp(linspace(lo,hi,n));
        points([1,end])=bounds;
        scores=arrayfun(@(point)evaluate(point,stage),points);
        grid=struct('d',points,'scores',scores,'bestGridRho',min(scores,[],'omitnan'));
    end

    function value=evaluate(gain,stage)
        % Avoid binary64 duplicates, including shared points in the two grids.
        hit=find(gains(1:used)==gain,1);
        if ~isempty(hit), value=radii(hit); return; end
        if used==o.MaxEvaluations
            exhausted=true;
            value=NaN;
            return
        end
        used=used+1;
        gains(used)=gain;
        stages(used)=stage;
        s.alpha=gain;
        try
            A=comp_design.matrix(c,s,lin);
            [radii(used),residuals(used),conditions(used),issues(used)]=comp_design.score(A);
        catch err
            issues(used)=string(err.identifier)+": "+string(err.message);
        end
        value=radii(used);
    end
end
