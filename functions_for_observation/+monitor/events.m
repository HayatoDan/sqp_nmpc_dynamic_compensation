function [events,tableOut]=events(q,c)
    %EVENTS 保存した観測列からentry/exit episodeを作る。連続crossing rootではない。
    events=struct('type',{},'category',{},'source',{},'identifier',{},'detectedTime',{}, ...
        'index',{},'phase',{},'quantity',{},'bound',{},'signedMargin',{},'units',{}, ...
        'firstOccurrence',{},'transition',{},'episode',{},'worstMargin',{},'state',{}, ...
        'thetaRad',{},'omegaRadPerSecond',{},'torqueNm',{},'continued',{}, ...
        'referenceVerified',{},'message',{});
    % All fine-grid and ODE accepted-point physical observations are retained.
    [time,order]=sort([q.fineTime,q.odeTime]);
    states=[q.finePhysical,q.odeState];
    states=states(:,order);
    sources=[repmat({'fineGrid'},1,numel(q.fineTime)),repmat({'odeAccepted'},1,numel(q.odeTime))];
    sources=sources(order);
    active=false(2,3);
    episode=zeros(2,3);
    entryIndex=zeros(2,3);
    quantity={'angle','angularVelocity','torque'};
    units={'rad','rad/s','N m'};
    bounds=[c.m.cfg.physicalStateLimits;c.m.cfg.physicalInputLimit];
    for k=1:numel(time)
        z=states(:,k);
        values=[c.m.cfg.Sx*z(1:2);c.m.cfg.su*c.Cu*z(2+(1:c.p))];
        margins=bounds-abs(values);
        for j=1:3
            for a=1:2
                condition=margins(j)<=0;
                if a==2,condition=margins(j)<0;
                end
                type='PHYSICAL_CONTACT';
                if a==2,type='PHYSICAL_EXCEEDANCE';
                end
                if condition&&~active(a,j)
                    episode(a,j)=episode(a,j)+1;
                    append(type,sources{k},'',time(k),k,'physical',quantity{j},bounds(j),margins(j),units{j},episode(a,j),'entry',z,'Observed boundary contact/exceedance;unsaturated unconstrained-model continuation');
                    entryIndex(a,j)=numel(events);
                elseif ~condition&&active(a,j)
                    append(type,sources{k},'',time(k),k,'physical',quantity{j},bounds(j),margins(j),units{j},episode(a,j),'exit',z,'Observed return inside configured bound');
                end
                if condition
                    ix=entryIndex(a,j);
                    events(ix).worstMargin=min(events(ix).worstMargin,margins(j));
                end
                active(a,j)=condition;
            end
        end
    end
    loss=find(~q.referenceValid,1);
    if ~isempty(loss)
        append('REFERENCE_VALIDITY_LOSS',q.referenceSource{loss},q.referenceReason{loss},q.fineTime(loss),loss,'reference','KKT branch',NaN,NaN,'',1,'entry',q.finePhysical(:,loss),'Reference missing;later roots do not revalidate the same selected branch');
    end
    if ~isempty(q.preprojection)
        switched=squeeze(any(any(q.preprojection<=0,1),2));
        prev=false;
        ep=0;
        for j=1:numel(switched)
            now=switched(j);
            if now~=prev
                if now
                    ep=ep+1;
                    transition='entry';
                else
                    transition='exit';
                end
                append('ADMM_PROJECTION_BRANCH','sampleADMM','',q.sampleTime(j),j,'sample','preprojection',0,min(q.preprojection(:,:,j),[],'all'),'normalized slack',ep,transition,q.physical(:,j),'At least one projection differs from the origin smooth branch;actual max projection retained');
            end
            prev=now;
        end
    end
    if strcmp(q.integrationStatus,'TERMINATED_NUMERICAL')
        f=q.failure;
        z=q.finePhysical(:,end);
        append('NUMERICAL_TERMINATION','runner',f.identifier,f.time,f.sampleIndex,f.phase,'forward calculation',NaN,NaN,'',1,'entry',z,f.message);
        events(end).category='FATAL';
        events(end).continued=false;
    end
    if ~isempty(events)
        [~,ix]=sort([events.detectedTime]);
        events=events(ix);
    end
    % Scalar/character fields for readable CSV;full dynamic state stays in eventRecords MAT/JSON.
    flat=rmfield(events,'state');
    tableOut=struct2table(flat,'AsArray',true);
    function append(type,src,id,t,idx,phase,quant,bound,margin,unit,ep,trans,z,message)
        physical=[c.m.cfg.Sx*z(1:2);c.m.cfg.su*c.Cu*z(2+(1:c.p))];
        verified=true;
        if any(~q.referenceValid),verified=t<q.fineTime(find(~q.referenceValid,1));
        end
        events(end+1)=struct('type',type,'category','MONITORING','source',src,'identifier',id,'detectedTime',t, ...
            'index',idx,'phase',phase,'quantity',quant,'bound',bound,'signedMargin',margin,'units',unit, ...
            'firstOccurrence',ep==1&&strcmp(trans,'entry'),'transition',trans,'episode',ep,'worstMargin',margin,'state',z, ...
            'thetaRad',physical(1),'omegaRadPerSecond',physical(2),'torqueNm',physical(3), ...
            'continued',any(q.fineTime>t),'referenceVerified',verified,'message',message);
    end
end
