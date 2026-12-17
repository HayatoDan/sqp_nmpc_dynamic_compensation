function review=independent_verify(e)
    %INDEPENDENT_VERIFY producerの高位bound関数を呼ばず、sourceと全不等式を検査。
    % 共有するのは低位の厳密整数行列/有理数/平方根端点だけ。
    a=e.candidate;
    D=nmpc.dimensions(a.cfg.N);
    b=e.local;
    st=e.stored;
    certificate=e.certificate;
    f=@certification.f;
    assert(strcmp(a.cfg.kind,'DYNAMIC'),'certificate:DesignScope','Proof requires a dynamic realization');
    coeff=f(a.cfg.alpha);
    assert(isAlways(coeff(1)>0)&&isAlways(coeff(4)>0)&&isAlways(coeff(2)*coeff(3)<0)&& ...
        isAlways(coeff(1)*coeff(4)+coeff(2)*coeff(3)>0),'certificate:DesignScope','Unsupported exact Alpha gains');
    u=@certification.up;
    Z=@certification.Mat.zeros;
    I=@certification.Mat.eye;
    M=@certification.Mat.fromDouble;
    stack=@certification.Mat.stack;
    ex=certification.review_origin(a);
    H=ex.H;
    A=ex.A;
    G=ex.G;
    S=e.centers.S;
    rho=f(a.rho);
    hv=H.exact;
    assert(isAlways(b.h0>0));
    % Separate Sylvester calculation for every state-cost block.
    for node=0:a.cfg.N
        ids=2*node+(1:2);
        B=hv(ids,ids)-b.h0*sym(eye(2));
        assert(isAlways(B(1,1)>0)&&isAlways(det(B)>0));
    end
    assert(all(isAlways(diag(hv(D.e+1:D.n,D.e+1:D.n))>=b.h0)));
    assert(isequal(a.G,[eye(D.n);-eye(D.n)])&&all(a.b>0)&&isequal(a.wstar,[zeros(D.n,1);a.b;zeros((D.g+D.e),1)]));
    assert(isAlways(b.Hnorm>=H.op)&&isAlways(b.A0norm>=A.op)&&isAlways(b.Gnorm>=G.op));
    Y=M(a.Y0);
    inverseError=I(D.p)-Y*ex.J;
    assert(isAlways(inverseError.op<1)&&isAlways(b.gamma>=Y.op/(1-inverseError.op)));
    Pperm=M(a.permutation);
    sr=ex.J*Pperm.'*S+M(a.Rx);
    assert(isAlways(b.sensitivityError>=b.gamma*sr.norm)&&isAlways(b.sensitivityNorm>=S.op+b.sensitivityError));
    cfg=a.cfg;
    p=cfg.physical;
    sx=f(cfg.Sx(1,1));
    sv=f(cfg.Sx(2,2));
    g1=sv/sx+f(p.g)*sx/(f(p.l)*sv)+f(p.b)/(f(p.m)*f(p.l)^2)+f(cfg.su)/(f(p.m)*f(p.l)^2*sv);
    g2=f(p.g)*sx^2/(f(p.l)*sv);
    g3=f(p.g)*sx^3/(f(p.l)*sv);
    assert(isAlways(b.g1>=g1)&&isAlways(b.g2>=g2)&&isAlways(b.g3>=g3));
    t=[sym(1),sym(0),sym(0)];
    k1=jet(t);
    k2=jet(t+f(cfg.delta)*k1/2);
    k3=jet(t+f(cfg.delta)*k2/2);
    k4=jet(t+f(cfg.delta)*k3);
    t=t+f(cfg.delta)*(k1+2*k2+2*k3+k4)/6;
    for j=1:3

        t(j)=u(t(j));
    end
    assert(isAlways(b.D2>=t(2))&&isAlways(b.D3>=t(3)));
    assert(isAlways(b.aLip>=2*b.D2)&&isAlways(b.hLip>=2*b.D2)&&isAlways(b.LR>=6*b.D2+2*b.D3));
    assert(isAlways(b.R<=sym(1)/16)&&isAlways(b.R<=b.h0/(16*b.hLip))&&isAlways(b.R<=b.bmin/16));
    assert(isAlways(b.X<=b.R/(4*max(sym(1),b.sensitivityNorm)))&&isAlways(b.bmin<=min(f(a.b))));
    assert(isAlways(b.gamma*b.LR*b.R<=sym(1)/16));
    assert(isAlways(b.sensitivityNorm*b.X+b.gamma*b.LR*b.R^2/2<b.R/2));
    assert(isAlways(b.Lstar>=b.sensitivityNorm/(1-b.gamma*b.LR*b.R)));
    assert(isAlways(b.cb>=b.gamma/(1-b.gamma*b.LR*b.R)*b.LR*b.Lstar^2/2));
    Js=M(a.Js);
    P=M(a.P);
    R=M(a.R);
    X=M(a.X);
    assert(isequal(a.P,a.P.'));
    r1=I(D.aug)-R*X;
    r2=P-R.'*R;
    assert(isAlways(st.mP<=((1-r1.op)/X.op)^2-r2.op)&&isAlways(st.mP>0));
    decrement=P-(Js.'*P)*Js-I(D.aug);
    assert(isAlways(st.qP<=1-decrement.op)&&isAlways(st.qP>0));
    assert(isAlways(st.MP>=P.op));
    PJ=P*Js;
    assert(isAlways(st.BP>=PJ.op));
    % 全入力の32段残差。primal/dual式をproducerと別の結合順で評価。
    gram=G.'*G+A.'*A;
    K=H+gram.scale(rho);
    kinv=u(1/(b.h0+2*rho));
    QZ=Z(D.n,D.q);
    QZ.a(:,1:D.n)=sym(eye(D.n));
    EX=Z(D.e,D.q);
    EX.a(1:2,(D.p+(1:2)))=-sym(eye(2));
    W=Z(D.w,D.q);
    W.a(:,(D.p+2+(1:D.w)))=sym(eye(D.w));
    err=sym(0);
    for j=1:a.cfg.admmIterations
        next=e.centers.W{j};
        V=next.sub(1:D.n);
        oldS=W.sub((D.n+(1:D.g)));
        oldG=W.sub((D.n+D.g+(1:D.g)));
        oldH=W.sub((D.n+2*D.g+(1:D.e)));
        first=G.'*(G*QZ+oldS+oldG);
        second=A.'*(A*QZ+EX+oldH);
        residual=K*V+H*QZ+first.scale(rho)+second.scale(rho);
        slack=next.sub((D.n+(1:D.g)))+oldG+G*(V+QZ);
        dual=next.sub((D.n+2*D.g+(1:D.e)))-(oldH+A*(V+QZ)+EX);
        vg=u(kinv*(residual.norm+rho*(2*G.op+A.op)*err));
        sg=u(err+G.op*vg+slack.norm);
        hg=u(err+A.op*vg+dual.norm);
        err=u(vg+sg+hg);
        inequalityDual=next.sub((D.n+D.g+(1:D.g)));
        assert(isAlways(inequalityDual.norm==0));
        W=next;
    end
    % 全readoutを明示してsample時点の乗数を引く。
    embed=Z(D.q,D.aug);
    embed.a(1:D.p,(2+(1:D.p)))=sym(eye(D.p));
    embed.a((D.p+(1:2)),1:2)=sym(eye(2));
    embed.a((D.p+2+(1:D.w)),(D.ny+(1:D.w)))=sym(eye(D.w));
    embed=embed+stack({stack({S,Z(D.p,(D.aug-2))},2),Z((D.q-D.p),D.aug)},1);
    warm=W*embed;
    linearError=u(err*(b.sensitivityNorm+3+b.sensitivityError)+W.op*b.sensitivityError);
    first=warm.sub(1:D.n);
    second=warm.sub((D.n+D.g+(1:D.g)));
    second=second.scale(rho);
    third=warm.sub((D.n+2*D.g+(1:D.e)));
    third=third.scale(rho);
    direction=stack({first,second,third},1);
    sampleDual=Z(D.p,D.aug);
    sampleDual.a((D.n+(1:D.g+D.e)),(D.n+2+(1:D.g+D.e)))=sym(eye((D.g+D.e)));
    sampleDual=sampleDual+stack({Z(D.n,D.aug),stack({S.sub((D.n+(1:D.g+D.e))),Z((D.g+D.e),(D.aug-2))},2)},1);
    direction=direction-sampleDual;
    held=certification.review_held(a,ex,S,b,e.bridge.heldDegree);
    hd=held.held-Js.sub(1:D.ny);
    wd=warm-Js.sub((D.ny+(1:D.w)));
    dd=direction-Js.sub((D.ny+D.w+(1:D.p)));
    % Stack primal/dual readout scales its warm-state error by max(1,rho).
    eps=u(hd.norm+held.error+wd.norm+dd.norm+(1+max(sym(1),rho))*linearError+b.sensitivityError);
    assert(isAlways(certificate.epsilonJ>=eps),'certification:ReviewBridge','Independent source bridge exceeds claimed epsilon');
    checkDomain(e.joint,sym(1),false);
    checkDomain(e.full,b.Lstar+1,true);
    tau=f(a.tau);
    forced=abs(coeff(2)/coeff(1));
    Pg=b.Lstar+1+(abs(coeff(3))*max(sym(1),forced)+abs(coeff(4)))*f(a.cfg.delta)/tau;
    assert(isAlways(certificate.optimizerGain>=Pg)&&isAlways(certificate.compensatorGain>=1+forced));
    Ex=1/(1-b.g1*f(a.cfg.delta));
    assert(isAlways(b.g1*f(a.cfg.delta)<1));
    Xg=Ex*(1+b.fu*f(a.cfg.delta)*certificate.optimizerGain);
    assert(isAlways(certificate.plantGain>=Xg));
    flowRemainder=(1+b.Lstar)*f(a.cfg.delta)*Ex*(b.fu*b.cb+b.g2*certificate.plantGain^2/2)+b.cb*(1+certificate.plantGain^2);
    assert(isAlways(certificate.CR>=flowRemainder+(1+max(sym(1),rho))*e.full.E+b.cb));
    assert(isAlways(certificate.cI>=certificate.plantGain+certificate.optimizerGain+b.Lstar*certificate.plantGain+certificate.compensatorGain));
    for cap=[e.full.caps,b.X/certificate.plantGain,b.R/certificate.optimizerGain,e.joint.r32/(b.Lstar+3),sym(1)/16]

        assert(isAlways(certificate.rDomain<=cap/2));
    end
    assert(isAlways(certificate.cI*certificate.rDomain<certificate.rhoF));
    assert(isAlways(certificate.rhoF<=min([b.X,b.R/(b.Lstar+1),sym(1)])/2));
    assert(isAlways(certificate.qSource<=st.qP-2*st.BP*eps-st.MP*eps^2)&&isAlways(certificate.qSource>0));
    assert(isAlways(certificate.kappa>=eps+certificate.CR*certificate.rCert));
    assert(isAlways(certificate.qEff<=st.qP-2*st.BP*certificate.kappa-st.MP*certificate.kappa^2)&&isAlways(certificate.qEff>0));
    assert(isAlways(certificate.ellipsoidLevel>0)&&isAlways(certificate.ellipsoidLevel/st.mP<=certificate.rCert^2/4));
    assert(isAlways(certificate.outerRadius^2>=certificate.ellipsoidLevel/st.mP)&&isAlways(certificate.outerRadius<certificate.rCert));
    assert(isAlways(certificate.innerRadius^2<=certificate.ellipsoidLevel/st.MP)&&isAlways(certificate.innerRadius>0));
    assert(isAlways(certificate.rCert<certificate.rDomain)&&isAlways(certificate.theta>=1-certificate.qEff/st.MP));
    assert(isAlways(certificate.theta>0)&&isAlways(certificate.theta<1));
    assert(isAlways(certificate.physicalDecayRateLower<=(1-certificate.theta)/(2*f(a.cfg.delta)))&&isAlways(certificate.physicalDecayRateLower>0));
    [rootTheta,~]=certification.sqrt_bounds(certificate.theta);
    prefactor=(certificate.cI+certification.sqrt_up(sym(2)))*certification.sqrt_up(st.MP/st.mP)/rootTheta;
    assert(isAlways(certificate.intersamplePrefactor>=prefactor));
    review=struct('passed',true,'method','Separate explicit-RK4,Horner/full191 lift,alternate exact residual association,independent scalar inequality checks', ...
        'epsilonJ',eps,'qSource',certificate.qSource,'qEff',certificate.qEff,'rCert',certificate.rCert, ...
        'scope','Same-agent independent-formulation exact-arithmetic verification;not external peer review');
    function out=jet(v)
        first=v(1)+1;
        out=[u(b.g1*first),u(b.g2*first^2+b.g1*v(2)),u(b.g3*first^3+3*b.g2*first*v(2)+b.g1*v(3))];
    end
    function checkDomain(domain,Pgain,remainder)
        ab=b.A0norm+b.aLip*b.R;
        hlow=b.h0-b.hLip*b.R;
        assert(isAlways(hlow>0)&&isAlways(domain.ki>=1/(hlow+2*rho)));
        Kupper=b.Hnorm+b.hLip*b.R+rho*(2+domain.ab^2);
        incoming=sym(1);
        rem=sym(0);
        for stage=1:a.cfg.admmIterations
            item=domain.stages{stage};
            primal=domain.ki*(b.Hnorm*Pgain+rho*b.Gnorm*(b.Gnorm*Pgain+2*incoming)+rho*domain.ab*(domain.ab*Pgain+1+incoming));
            assert(isAlways(domain.ab>=ab)&&isAlways(item.primalGain>=primal));
            proj=b.Gnorm*(item.primalGain+Pgain)+incoming;
            assert(isAlways(item.preprojectionGain>=proj));
            assert(isAlways(item.radiusCap<=b.bmin/(2*item.preprojectionGain)));
            outgoing=item.primalGain+item.preprojectionGain+incoming+domain.ab*item.primalGain+domain.ab*Pgain+1;
            assert(isAlways(item.outgoing>=outgoing));
            assert(isAlways(item.primalEigenLower<=hlow+2*rho)&&isAlways(item.primalEigenLower>0));
            assert(isAlways(item.rcond1Lower<=1/(D.n*Kupper*domain.ki))&&isAlways(item.rcond1Lower>sym(1)/10^14));
            if remainder
                cp=b.Hnorm+rho*b.Gnorm^2+rho*b.A0norm^2;
                cw=rho*(2*b.Gnorm+b.A0norm);
                Lk=b.hLip+rho*(2*b.A0norm*b.aLip+b.aLip^2*b.R);
                rhs2=rho*(b.aLip*Pgain*(b.A0norm*Pgain+1+incoming)+domain.ab*b.D2*Pgain^2);
                vr=domain.ki*(cp*b.cb+cw*rem+rhs2+Lk*Pgain*item.primalGain);
                sr=b.Gnorm*(vr+b.cb)+rem;
                hr=rem+b.A0norm*vr+b.A0norm*b.cb+b.aLip*Pgain*item.primalGain+b.D2*Pgain^2;
                assert(isAlways(item.outgoingRemainder>=vr+sr+hr));
            end
            assert(isAlways(domain.r32<=item.radiusCap/2)&&isAlways(domain.r32<=1/(2*item.outgoing)));
            incoming=item.outgoing;
            rem=item.outgoingRemainder;
        end
        assert(isAlways(domain.r32>0)&&isAlways(domain.r32<=b.R/(2*Pgain))&&isAlways(domain.r32<=b.X/2));
    end
end
