function result=bridge(a,b,ex,centers)
    D=nmpc.dimensions(a.cfg.N);
    %BRIDGE 全162入力列/32段を厳密残差で囲い、全288source Jacobian誤差を得る。
    u=@certification.up;
    f=@certification.f;
    Z=@certification.Mat.zeros;
    I=@certification.Mat.eye;
    stack=@certification.Mat.stack;
    rho=f(a.rho);
    A=ex.A;
    H=ex.H;
    G=ex.G;
    gram=G.'*G+A.'*A;
    K=H+gram.scale(rho);
    ki=u(1/(b.h0+2*rho));
    aa=A.op;
    gg=G.op;
    sampleZ=Z(D.n,D.q);
    sampleZ.a(:,1:D.n)=sym(eye(D.n));
    EX=Z(D.e,D.q);
    EX.a(1:2,(D.p+(1:2)))=-sym(eye(2));
    W=Z(D.w,D.q);
    W.a(:,(D.p+2+(1:D.w)))=sym(eye(D.w));
    error=sym(0);
    stages=cell(1,a.cfg.admmIterations);
    for j=1:a.cfg.admmIterations
        oldS=W.sub((D.n+(1:D.g)));
        oldUg=W.sub((D.n+D.g+(1:D.g)));
        oldUh=W.sub((D.n+2*D.g+(1:D.e)));
        next=centers.W{j};
        V=next.sub(1:D.n);
        SL=next.sub((D.n+(1:D.g)));
        UG=next.sub((D.n+D.g+(1:D.g)));
        UH=next.sub((D.n+2*D.g+(1:D.e)));
        inequalityTerm=G.'*(G*sampleZ+oldS+oldUg);
        equalityTerm=A.'*(A*sampleZ+EX+oldUh);
        rhs=H*sampleZ+inequalityTerm.scale(rho)+equalityTerm.scale(rho);
        rv=K*V+rhs;
        rs=SL+G*V+G*sampleZ+oldUg;
        rh=UH-oldUh-A*V-A*sampleZ-EX;
        assert(isAlways(UG.norm==0));
        ve=u(ki*(rho*(2*gg+aa)*error+rv.norm));
        se=u(gg*ve+error+rs.norm);
        he=u(error+aa*ve+rh.norm);
        error=u(ve+se+he);
        stages{j}=struct('stage',j,'primalResidual',rv.norm,'slackResidual',rs.norm,'equalityDualResidual',rh.norm,'warmError',error);
        W=next;
        fprintf('Exact source bridge stage%d/%d,error%s\n',j,a.cfg.admmIterations,char(vpa(error,8)));
    end
    S=centers.S;
    embed=Z(D.q,D.aug);
    embed.a(1:D.p,(2+(1:D.p)))=sym(eye(D.p));
    embed.a((D.p+(1:2)),1:2)=sym(eye(2));
    embed.a((D.p+2+(1:D.w)),(D.ny+(1:D.w)))=sym(eye(D.w));
    embed=embed+stack({stack({S,Z(D.p,(D.aug-2))},2),Z((D.q-D.p),D.aug)},1);
    warm=W*embed;
    emap=u(error*(b.sensitivityNorm+3+b.sensitivityError)+W.op*b.sensitivityError);
    C=Z(D.p,D.w);
    C.a(1:D.n,1:D.n)=sym(eye(D.n));
    dual=Z(D.p,D.w);
    dual.a((D.n+(1:D.g)),(D.n+D.g+(1:D.g)))=sym(eye(D.g));
    dual.a((D.n+D.g+(1:D.e)),(D.n+2*D.g+(1:D.e)))=sym(eye(D.e));
    C=C+dual.scale(rho);
    dp=Z(D.p,D.aug);
    dp.a((D.n+(1:D.g+D.e)),(D.n+2+(1:D.g+D.e)))=sym(eye((D.g+D.e)));
    dp=dp+stack({Z(D.n,D.aug),stack({S.sub((D.n+(1:D.g+D.e))),Z((D.g+D.e),(D.aug-2))},2)},1);
    direction=C*warm-dp;
    Js=certification.Mat.fromDouble(a.Js);
    warmDifference=warm-Js.sub((D.ny+(1:D.w)));
    directionDifference=direction-Js.sub((D.ny+D.w+(1:D.p)));
    held=certification.held_exact(a,ex,S,b);
    heldDifference=held.held-Js.sub(1:D.ny);
    heldError=u(heldDifference.norm+held.error);
    % Full readout C=diag(I,rho I,rho I):its norm is max(1,rho),not always1.
    readoutGain=max(sym(1),rho);
    eps=u(heldError+warmDifference.norm+emap+directionDifference.norm+readoutGain*emap+b.sensitivityError);
    result=struct('epsilonJ',eps,'heldError',heldError,'warmCenterDifference',warmDifference.norm, ...
        'directionCenterDifference',directionDifference.norm,'warmSourceError',emap, ...
        'heldTail',held.tail,'heldAlpha',held.alpha, ...
        'sensitivityError',b.sensitivityError,'stages',{stages},'heldDegree',held.degree);
end
