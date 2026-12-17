function a=trajectory(q,c,saveReference)
    % Post-selection offline diagnostics for valid, strictly inactive QPs.
    t=paper_output.coordinates(c);
    pRows=c.dimensions.nx+(1:c.p);
    a=struct('time',q.fineTime,'sampleTime',q.sampleTime,'referenceValid',q.referenceValid, ...
        'physical',[q.physicalUnits.thetaRad;q.physicalUnits.omegaRadPerSecond;q.physicalUnits.torqueNm], ...
        'bounds',[q.spec.physicalStateLimits;q.spec.physicalInputLimit], ...
        'referenceLoss',[],'qpValid',false(size(q.sampleTime)), ...
        'sqpError',nan(size(q.fineTime)),'warmError',nan(size(q.sampleTime)), ...
        'directionError',nan(size(q.sampleTime)));
    invalid=find(~q.referenceValid,1);
    if ~isempty(invalid)
        a.referenceLoss=q.fineTime(invalid);
    end
    valid=q.referenceValid&all(isfinite(q.fineStar),1);
    a.sqpError(valid)=vecnorm(t.p*(q.finePhysical(pRows,valid)-q.fineStar(:,valid)));
    if nargin>=3&&saveReference
        samples=numel(q.sampleTime);
        a.qpReference=struct('warm',nan(c.w,samples),'direction',nan(c.p,samples), ...
            'minimumSlack',nan(1,samples),'rcond',nan(1,samples),'residual',nan(1,samples));
    end
    for k=1:numel(q.sampleTime)
        if ~all(isfinite(q.star(:,k)))
            continue;
        end
        p=q.physical(pRows,k);
        sample=struct('p',p,'x',q.physical(1:c.dimensions.nx,k));
        Q=nmpc.assemble(sample,c);
        H=full(Q.H);
        A=full(Q.A);
        [~,flag]=chol(H);
        K=[H,A.';A,zeros(c.e)];
        condition=rcond(K);
        if isfield(a,'qpReference'), a.qpReference.rcond(k)=condition; end
        if flag~=0||condition<1e-12
            continue;
        end
        rhs=-[Q.c;Q.h];
        v=K\rhs;
        dz=v(1:c.n);
        mu=v(c.n+(1:c.e));
        slack=-Q.g-Q.G*dz;
        residual=norm(K*v-rhs,inf);
        if isfield(a,'qpReference')
            a.qpReference.minimumSlack(k)=min(slack);
            a.qpReference.residual(k)=residual;
        end
        if min(slack)<=1e-10||residual>1e-10*max(1,norm(rhs,inf))
            continue;
        end
        w=[dz;slack;zeros(c.g,1);mu/q.spec.rhoADMM];
        d=[dz;zeros(c.g,1);mu]-[zeros(c.n,1);p(c.n+1:end)];
        if isfield(a,'qpReference')
            a.qpReference.warm(:,k)=w;
            a.qpReference.direction(:,k)=d;
        end
        a.qpValid(k)=true;
        a.warmError(k)=norm(t.w*(q.warm(:,k)-w));
        a.directionError(k)=norm(t.p*(q.pending(:,k)-d));
    end
end
