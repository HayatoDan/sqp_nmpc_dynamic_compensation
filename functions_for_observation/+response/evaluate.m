function a=evaluate(q,c,T,A,o,tr)
    % The stored sample is pre-solve, after publication at the boundary.
    if nargin<6
        tr=comp_design.trajectory(q,c);
    end
    nx=c.dimensions.nx;
    p=c.p;
    ny=size(q.physical,1);
    valid=all(isfinite(q.star),1);
    V=nan(size(T,1),numel(q.time));
    V(:,valid)=T*[q.physical(1:nx,valid);q.physical(nx+(1:p),valid)-q.star(:,valid); ...
        q.physical(nx+p+1:end,valid);q.warm(:,valid)-c.wstar;q.held(:,valid)];
    linear=nan(size(V));
    assert(valid(1),'response:Initialization','A valid initial reference is required');
    linear(:,1)=V(:,1);
    for k=2:size(V,2)
        if ~valid(k), break; end
        linear(:,k)=A*linear(:,k-1);
    end
    VN=vecnorm(V);
    LN=vecnorm(linear);
    err=vecnorm(V-linear);
    E=[vecnorm(V(1:ny,:));vecnorm(V(ny+(1:c.w),:));vecnorm(V(ny+c.w+1:end,:))];
    E(4,:)=sum(E,1);
    common=q.time<=o.LinearComparisonSeconds+1e-12;
    hasCommon=abs(q.time(find(common,1,'last'))-o.LinearComparisonSeconds)<=1e-10&&all(valid(common));
    commonRelative=NaN;
    commonPhysical=NaN;
    if hasCommon&&VN(1)>0
        commonRelative=max(err(common))/VN(1);
        commonPhysical=max(vecnorm(V(1:nx,common)-linear(1:nx,common)))/VN(1);
    end
    trace=[q.finePhysical,q.odeState];
    physical=[c.m.cfg.Sx*trace(1:nx,:);c.m.cfg.su*c.Cu*trace(nx+(1:p),:)];
    [time,order]=sort([q.fineTime,q.odeTime]);
    physical=physical(:,order);
    bounds=tr.bounds;
    utilization=max(abs(physical)./bounds,[],2);
    excess=max(max(abs(physical)-bounds,[],2),0);
    violations=nan(3,1);
    for j=1:3
        k=find(abs(physical(j,:))>bounds(j),1);
        if ~isempty(k), violations(j)=time(k); end
    end
    physicalNorm=vecnorm(physical(1:nx,:));
    finalStateNorm=norm(tr.physical(1:nx,end));
    initialNorm=norm(tr.physical(1:nx,1));
    full=strcmp(q.integrationStatus,'COMPLETED_WINDOW');
    settling=NaN;
    outside=find(physicalNorm>o.SettlingStateNorm,1,'last');
    if full&&finalStateNorm<=o.SettlingStateNorm
        if isempty(outside)
            settling=0;
        elseif outside<numel(time)
            settling=time(outside+1);
        end
    end
    branch=NaN;
    if ~isempty(tr.referenceLoss), branch=tr.referenceLoss; end
    qpLoss=first_invalid(q.sampleTime,tr.qpValid);
    projection=arrayfun(@(k)all(q.preprojection(:,:,k)>0,'all'),1:numel(q.sampleTime));
    projectionLoss=first_invalid(q.sampleTime,projection);
    stop=min([q.fineTime(end)+eps(q.fineTime(end)),branch,qpLoss,projectionLoss,violations.'],[],'omitnan');
    fitted=response.identify(q.fineTime,tr.physical(1,:),stop,o);
    a=struct('trace',tr,'caseID',q.scenario.id,'label',q.name,'angleDeg',rad2deg(tr.physical(1,1)), ...
        'sampleTime',q.time,'V',V,'linear',linear,'valid',valid,'vNorm',VN,'linearNorm',LN,'linearError',err, ...
        'E',E,'v0',VN(1),'commonRelative',commonRelative,'commonPhysical',commonPhysical, ...
        'prefixRelative',ratio(max(err,[],'omitnan'),VN(1)),'physicalPeak',max(abs(physical),[],2), ...
        'utilization',utilization,'excess',excess,'violations',violations,'finalStateNorm',finalStateNorm, ...
        'stateRatio',ratio(finalStateNorm,initialNorm),'amplification',ratio(max(physicalNorm),initialNorm), ...
        'settling',settling,'referenceLoss',branch,'qpLoss',qpLoss,'projectionLoss',projectionLoss, ...
        'referenceDuration',sum(diff(q.fineTime).*(q.referenceValid(1:end-1)&q.referenceValid(2:end))), ...
        'observedDuration',q.fineTime(end),'fullWindow',full,'integrationStatus',q.integrationStatus, ...
        'constraintsSatisfied',full&&all(utilization<=1),'referenceMaintained',full&&all(q.referenceValid), ...
        'fitted',fitted);
end

function y=ratio(x,scale)
    y=NaN;
    if scale>0, y=x/scale; end
end

function invalid=first_invalid(time,valid)
    k=find(~valid,1);
    invalid=NaN;
    if ~isempty(k), invalid=time(k); end
end
