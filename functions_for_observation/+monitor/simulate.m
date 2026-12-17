function q=simulate(c,s,sc,o,hooks)
    %SIMULATE 観測だけを切り離す。sample/solve/releaseは証明対象原本をそのまま呼ぶ。
    % hooksはTask217テスト専用のrunner境界関数。公開設定には存在しない。
    if nargin<5
        hooks=[];
    end
    % 最初だけ有効なKKT解からoptimizerを初期化する。失敗時の代替値は作らない。
    init=initialize_state(c,s,sc);
    if ~isempty(o.InitialHeld)
        validateattributes(o.InitialHeld,{'double'},{'size',[c.p,1],'real','finite'});
        init.held=o.InitialHeld;
    end
    % 積分完了・参照有効性・物理制約・性能は別の状態として保存する。
    q=struct('spec',s,'modelHash',c.modelHash,'initialX',init.x,'initialP',init.p, ...
        'duration',s.duration,'status','NUMERICAL_WINDOW_COMPLETE','integrationStatus','COMPLETED_WINDOW', ...
        'critical',false,'failure',struct,'initializer',init,'scenario',sc,'observationOptions',o, ...
        'numericalMethod','primary','runtimeFeasibility','REAL_TIME_FEASIBILITY_NOT_ASSESSED');
    ny=numel(init.physical);
    p=c.p;
    w=c.w;
    m=s.admmIterations;
    q.time=[];
    q.physical=zeros(ny,0);
    q.warm=zeros(w,0);
    q.held=zeros(p,0);
    q.star=zeros(p,0);
    q.terminal=zeros(w,0);
    q.pending=zeros(p,0);
    q.inner=zeros(w,m+1,0);
    q.residuals=zeros(6,m,0);
    q.preprojection=zeros(c.g,m,0);
    for key={'projectionMinimum','rcondK','sampleTime','releaseTime','released','nlpResidual','optimizerBoxMargin'}
        q.(key{1})=[];
    end
    q.integrationChecks={};
    q.fineTime=[];
    q.finePhysical=zeros(ny,0);
    q.fineStar=zeros(p,0);
    q.fineReferenceMargin=[];
    q.referenceValid=false(1,0);
    q.referenceRootAvailable=false(1,0);
    q.referenceReason={};
    q.referenceSource={};
    q.finePhysicalMargin=[];
    q.physicalMargins=zeros(3,0);
    q.odeTime=[];
    q.odeState=zeros(ny,0);
    v=init.physical;
    warm=init.w;
    held=init.held;
    latched=false;
    packet=[];
    K=round(s.duration/s.delta);
    phase='initial';
    probeTime=0;
    k=0;
    lastTrace=[];
    lastFlow=[];
    try
        % 1周期の順序：標本化→次方向計算→前方向で連続積分→境界で公開。
        for k=0:K
            probeTime=k*s.delta;
            phase='sampleState';
            monitor.finite([v;warm;held],'sample/warm/held');
            q.time(end+1)=probeTime;
            q.physical(:,end+1)=v;
            q.warm(:,end+1)=warm;
            q.held(:,end+1)=held;
            q.star(:,end+1)=NaN;
            % 参照解は評価専用。枝喪失後は誤差を欠損にしてforward計算を続ける。
            phase='sampleReference';
            star=observe(probeTime,v);
            q.star(:,end)=star;
            if k==K
                break;
            end
            % Compute next packet but do not publish it during this held interval.
            phase='sampleADMM';
            sample=struct('p',v(2+(1:p)),'x',v(1:2));
            % 全warmから固定回数ADMMを計算する。結果はまだheldへ反映しない。
            [packet,tr]=nmpc.sample(sample,c,warm,held,probeTime,s);
            lastTrace=tr;
            if ~isempty(hooks)
                packet=hooks('afterSolve',k+1,packet);
            end
            monitor.finite([packet.warmPending;packet.directionPending],'required solver output');
            assert(isequal(size(packet.directionPending),[p,1])&&isequal(size(packet.warmPending),[w,1]),'monitor:Direction','Unusable direction dimension');
            assert(tr.updates==m&&tr.factorizations==1,'monitor:Iterations','Fixed-iteration contract failed');
            % 周期途中に新方向が公開されていないことを確認する。
            [wb,db,early]=nmpc.release(packet,probeTime+s.delta/2);
            assert(~early&&isequal(wb,warm)&&isequal(db,held),'monitor:Causality','Early publication');
            nu=size(q.pending,2)+1;
            q.terminal(:,nu)=packet.warmPending;
            q.pending(:,nu)=packet.directionPending;
            q.inner(:,:,nu)=tr.states;
            q.residuals(:,:,nu)=tr.residuals;
            q.preprojection(:,:,nu)=tr.preprojection;
            q.projectionMinimum(nu)=min(tr.preprojection,[],'all');
            q.rcondK(nu)=tr.rcond;
            q.sampleTime(nu)=probeTime;
            q.releaseTime(nu)=packet.releaseTime;
            q.released(nu)=false;
            a=tr.qp;
            pp=sample.p;
            q.nlpResidual(nu)=norm([a.c+a.G.'*pp(c.n+(1:c.g))+a.A.'*pp(c.n+c.g+(1:c.e));pp(c.n+(1:c.g));a.h],inf);
            q.optimizerBoxMargin(nu)=min(-a.g);
            phase='oldHeldInterval';
            [vn,dense,fi]=monitor.flow(v,held,c,s,'primary');
            if ~isempty(hooks)
                dense=hooks('afterFlow',k+1,dense);
                vn=dense(:,end);
            end
            lastFlow=struct('dense',dense,'observation',fi);
            % Keep only finite accepted points consistent with the observed finite interval.
            bad=find(any(~isfinite(dense),1),1);
            limit=s.delta;
            if ~isempty(bad),limit=(bad-2)*s.delta/4;
            end
            ix=fi.acceptedTime<=limit;
            q.odeTime=[q.odeTime,probeTime+fi.acceptedTime(ix)];
            q.odeState=[q.odeState,fi.acceptedState(:,ix)];
            q.integrationChecks{nu}=[];
            if ismember(nu,[1,2,10])&&isempty(bad)
                [~,other]=nmpc.flow(v,held,c,s,'independent');
                er=norm(dense-other,'fro')/max(1,norm(other,'fro'));
                q.integrationChecks{nu}=struct('cycle',nu,'relativeError',er,'primary',dense,'independent',other);
                assert(er<=1e-10,'monitor:FlowValidation','Independent held flow disagrees');
            end
            for j=2:4
                probeTime=k*s.delta+(j-1)*s.delta/4;
                phase='fineState';
                monitor.finite(dense(:,j),'fine state');
                phase='fineReference';
                observe(probeTime,dense(:,j));
            end
            phase='intervalEnd';
            probeTime=(k+1)*s.delta;
            monitor.finite(vn,'interval endpoint');
            % Release is unchanged,including full raw warm inheritance.
            phase='release';
            [wn,dn,ok]=nmpc.release(packet,packet.releaseTime);
            assert(ok&&isequal(wn,packet.warmPending)&&isequal(dn,packet.directionPending),'monitor:Causality','Invalid publication');
            assert(abs(packet.releaseTime-(k+1)*s.delta)<=1e-12,'monitor:Causality','Wrong release clock');
            q.released(nu)=true;
            v=vn;
            warm=wn;
            held=dn;
        end
    catch err
        q.status='TERMINATED_NUMERICAL';
        q.integrationStatus='TERMINATED_NUMERICAL';
        q.critical=true;
        q.failure=struct('identifier',err.identifier,'message',err.message,'phase',phase,'time',probeTime,'sampleIndex',k, ...
            'state',v,'warm',warm,'held',held,'packet',packet,'solverTrace',lastTrace,'integrationTrace',lastFlow,'stack',err.stack);
    end
    q.physicalUnits=struct('thetaRad',s.Sx(1,1)*q.finePhysical(1,:),'omegaRadPerSecond',s.Sx(2,2)*q.finePhysical(2,:), ...
        'torqueNm',s.su*c.Cu*q.finePhysical(2+(1:p),:));
    [q.eventRecords,q.events]=monitor.events(q,c);
    q.hasMonitoringEvents=any(strcmp({q.eventRecords.category},'MONITORING'));
    q.eventTypes=unique({q.eventRecords.type});
    q.firstEventTime=NaN;
    if ~isempty(q.eventRecords)
        q.firstEventTime=min([q.eventRecords.detectedTime]);
    end
    q.physicalConstraintStatus='INSIDE_OBSERVED';
    if any(strcmp(q.eventTypes,'PHYSICAL_CONTACT'))
        q.physicalConstraintStatus='CONTACT_OBSERVED';
    end
    if any(strcmp(q.eventTypes,'PHYSICAL_EXCEEDANCE'))
        q.physicalConstraintStatus='EXCEEDANCE_OBSERVED';
    end
    q.referenceValidityDefinition='Unchanged inactive-branch numerical diagnostics before first loss;not uniform/certificate-neighborhood verification';
    q.referenceValidity='DIAGNOSTICALLY_VERIFIED_OBSERVATIONS';
    if latched,q.referenceValidity='LOST_NOT_AUTOMATICALLY_REVALIDATED';
    end
    function star=observe(t,z)
        monitor.finite(z,'observed state');
        i=numel(q.fineTime)+1;
        q.fineTime(i)=t;
        q.finePhysical(:,i)=z;
        q.fineStar(:,i)=NaN;
        q.referenceValid(i)=false;
        q.referenceRootAvailable(i)=false;
        q.referenceReason{i}='NOT_EVALUATED';
        q.referenceSource{i}=phase;
        q.fineReferenceMargin(i)=NaN;
        value=[s.Sx*z(1:2);s.su*c.Cu*z(2+(1:p))];
        mar=[s.physicalStateLimits;s.physicalInputLimit]-abs(value);
        q.physicalMargins(:,i)=mar;
        q.finePhysicalMargin(i)=min(mar);
        [star,available,valid,margin,reason]=monitor.reference(z,c,latched);
        if ~valid
            latched=true;
        end
        q.fineStar(:,i)=star;
        q.referenceValid(i)=valid;
        q.referenceRootAvailable(i)=available;
        q.referenceReason{i}=reason;
        q.fineReferenceMargin(i)=margin;
    end
end
