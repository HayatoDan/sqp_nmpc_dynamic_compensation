function [search,c]=search(cfg,o,folder,c,staticReference)
    if nargin<4, c=nmpc.context(cfg); end
    if nargin<5, staticReference=[]; end
    assert(exist('patternsearch','file')~=0,'compDesign:PatternsearchUnavailable', ...
        'DYNAMIC/AUTO cache misses require Global Optimization Toolbox (patternsearch)');
    policy=comp_design.solver_policy('DYNAMIC',o.LogTolerance);
    baseline=comp_design.reference;
    s=nmpc.spec(cfg,'DYNAMIC',comp_design.alpha_realization(baseline));
    lin=nmpc.linear(c,s,'primary');

    bounds=[o.AlphaABounds;o.AlphaDBounds;o.AlphaDCBounds].';
    lo=log(bounds(1,:));
    hi=log(bounds(2,:));
    points=nan(o.MaxEvaluations,3);
    radii=nan(o.MaxEvaluations,1);
    residuals=radii;
    conditions=radii;
    stages=strings(o.MaxEvaluations,1);
    issues=stages;
    used=0;
    reused=0;
    denied=0;

    refs=[baseline; bounds(2,1),1,1; o.ReferencePoints];
    names=["historical_reference";"unit_gain";repmat("configured_reference",size(o.ReferencePoints,1),1)];
    inclusion=struct('candidate',[],'rho',NaN,'expectedRho',NaN,'internalRadius',NaN,'status','NO_STATIC_AUTO');
    if ~isempty(staticReference)
        gain=staticReference.gain;
        theta=[bounds(2,1),gain,gain];
        internal=exp(-theta(1)*cfg.delta/cfg.tauS);
        inclusion=struct('candidate',theta,'rho',NaN,'expectedRho',max(staticReference.rho,internal), ...
            'internalRadius',internal,'status','OUTSIDE_GAIN_BOUNDS');
        if is_eligible(theta)
            refs(end+1,:)=theta;
            names(end+1,1)="static_equivalent";
        end
    end
    referenceRadii=nan(size(names));
    referenceEligible=is_eligible(refs);
    for k=1:numel(names)
        referenceRadii(k)=evaluate(refs(k,:),names(k));
    end
    if names(end)=="static_equivalent"
        inclusion.rho=referenceRadii(end);
        inclusion.status='NUMERICALLY_UNRESOLVED';
        if isfinite(inclusion.rho)
            assert(abs(inclusion.expectedRho-inclusion.rho)<=1e-8, ...
                'compDesign:StaticInclusion','Static-equivalent complete map differs from its block-triangular spectrum');
            inclusion.status='INTERNAL_MODE_DOMINATES';
            if inclusion.internalRadius<=staticReference.rho
                inclusion.status='STATIC_RADIUS_INCLUDED';
            end
        end
    end

    main=grid_search(o.GridSize,"main_grid");
    repeat=grid_search(o.CheckGridSize,"check_grid");
    % Use the best eligible reference as one additional start.
    rank=referenceRadii;
    rank(~referenceEligible)=NaN;
    [bestReference,k]=min(rank,[],'omitnan');
    starts=[main.starts;repeat.starts];
    meshes=[repmat(main.mesh,size(main.starts,1),1);repmat(repeat.mesh,size(repeat.starts,1),1)];
    if isfinite(bestReference)
        starts(end+1,:)=log(refs(k,:));
        meshes(end+1,1)=main.mesh;
    end
    [~,uniqueStarts]=unique(starts,'rows','stable');
    local=cell(1,numel(uniqueStarts));
    for j=1:numel(uniqueStarts)
        k=uniqueStarts(j);
        allowance=floor((o.MaxEvaluations-used)/(numel(uniqueStarts)-j+1));
        local{j}=comp_design.native_local('DYNAMIC',policy,starts(k,:),lo,hi,meshes(k),allowance, ...
            @(x)evaluate(physical_points(x),"patternsearch"),@evaluation_count);
    end

    eligible=is_eligible(points(1:used,:));
    allowedRadii=radii(1:used);
    allowedRadii(~eligible)=NaN;
    [radius,index]=min(allowedRadii,[],'omitnan');
    history=table(points(1:used,1),points(1:used,2),points(1:used,3),radii(1:used), ...
        residuals(1:used),conditions(1:used),stages(1:used),issues(1:used),eligible, ...
        'VariableNames',{'alpha_A','alpha_D','alpha_DC','rho','eigenResidual','activeEigenCondition','stage','issue','eligible'});
    alpha=[];
    coefficients=[];
    nearBounds=false(1,3);
    if isfinite(radius)
        alpha=points(index,:);
        coefficients=comp_design.alpha_realization(alpha);
        nearBounds=min(log(alpha)-lo,hi-log(alpha))<.02;
        if strcmp(inclusion.status,'STATIC_RADIUS_INCLUDED')
            assert(radius<=staticReference.rho+1e-8,'compDesign:StaticInclusion','Dynamic candidate is worse than eligible static equivalent');
        end
    end
    search=struct('main',main,'repeat',repeat,'local',[local{:}],'options',o, ...
        'history',history,'alpha',alpha,'coefficients',coefficients,'rho',radius,'selectedEvaluation',index, ...
        'references',table(names,refs,referenceEligible,referenceRadii), ...
        'staticInclusion',inclusion,'nearBounds',nearBounds,'solver','patternsearch', ...
        'schema','matlab-native-3d-v1','budgetExhausted',used>=o.MaxEvaluations, ...
        'reusedEvaluations',reused,'deniedEvaluations',denied, ...
        'skippedStarts',nnz(cellfun(@(entry)entry.allowance==0,local)));
    writetable(history,fullfile(folder,'optimization_history.csv'));
    save(fullfile(folder,'optimization_history.mat'),'search','-v7.3');
    assert(isfinite(radius),'compDesign:NoCandidate','No finite candidate in the exploration bounds');

    function grid=grid_search(n,label)
        [X,Y,Z]=ndgrid(linspace(lo(1),hi(1),n),linspace(lo(2),hi(2),n),linspace(lo(3),hi(3),n));
        logPoints=[X(:),Y(:),Z(:)];
        gridPoints=physical_points(logPoints);
        scores=nan(size(X));
        for i=1:size(logPoints,1)
            scores(i)=evaluate(gridPoints(i,:),label);
        end
        [bestGrid,k]=min(scores(:),[],'omitnan');
        bestAlpha=[];
        if isfinite(bestGrid), bestAlpha=gridPoints(k,:); end
        rank=scores(:);
        steps=(hi-lo)/(n-1);
        selected=zeros(0,3);
        for i=1:o.Starts
            [value,k]=min(rank,[],'omitnan');
            if ~isfinite(value), break; end
            x=logPoints(k,:);
            selected(end+1,:)=x; %#ok<AGROW>
            rank(all(abs(logPoints-x)<=2*steps,2))=NaN;
        end
        grid=struct('scores',scores,'bestGridRho',bestGrid,'bestGridAlpha',bestAlpha, ...
            'starts',selected,'mesh',min(steps));
    end

    function theta=physical_points(x)
        theta=exp(x);
        % Correct roundoff in exp(log(bound)) at an active bound.
        theta=max(bounds(1,:),min(bounds(2,:),theta));
    end

    function eligible=is_eligible(theta)
        eligible=all(theta>=bounds(1,:)&theta<=bounds(2,:),2);
    end

    function n=evaluation_count
        n=used;
    end

    function value=evaluate(theta,label)
        hit=find(all(points(1:used,:)==theta,2),1);
        if ~isempty(hit)
            reused=reused+1;
            value=radii(hit);
            return
        end
        if used>=o.MaxEvaluations
            denied=denied+1;
            value=NaN;
            return
        end
        used=used+1;
        points(used,:)=theta;
        stages(used)=label;
        try
            A=comp_design.matrix(c,s,lin,comp_design.alpha_realization(theta));
            [radii(used),residuals(used),conditions(used),issues(used)]=comp_design.score(A);
        catch err
            issues(used)=string(err.identifier)+": "+string(err.message);
        end
        value=radii(used);
    end
end
