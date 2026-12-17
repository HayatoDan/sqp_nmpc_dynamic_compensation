function b=local_bounds(a,ex,S)
    D=nmpc.dimensions(a.cfg.N);
    %LOCAL_BOUNDS 全局所定数を新sourceから導出。旧m4定数は読み込まない。
    u=@certification.up;
    d=@certification.down;
    f=@certification.f;
    cfg=a.cfg;
    p=cfg.physical;
    sx=f(cfg.Sx(1,1));
    sv=f(cfg.Sx(2,2));
    mass=f(p.m);
    length=f(p.l);
    g1=u(sv/sx+f(p.g)*sx/(length*sv)+f(p.b)/(mass*length^2)+f(cfg.su)/(mass*length^2*sv));
    g2=u(f(p.g)*sx^2/(length*sv));
    g3=u(f(p.g)*sx^3/(length*sv));
    fu=u(f(cfg.su)/(mass*length^2*sv));
    t=[sym(1),sym(0),sym(0)];
    k1=rhs(t);
    k2=rhs(t+f(cfg.delta)*k1/2);
    k3=rhs(t+f(cfg.delta)*k2/2);
    k4=rhs(t+f(cfg.delta)*k3);
    for j=1:3

        t(j)=u(t(j)+f(cfg.delta)*(k1(j)+2*k2(j)+2*k3(j)+k4(j))/6);
    end
    jetHistory={t};
    H=ex.H;
    hv=H.exact;
    h0=hv(D.e+1,D.e+1)/2;
    for refinement=0:80
        if certification.hessian_lower_valid(hv,h0,D)
            break;
        end
        h0=h0/2;
    end
    assert(certification.hessian_lower_valid(hv,h0,D),'certification:Hessian','No verified positive original-objective lower bound');
    Y=certification.Mat.fromDouble(a.Y0);
    I=certification.Mat.eye(D.p);
    residual=I-Y*ex.J;
    er=residual.op;
    assert(isAlways(er<1));
    gamma=u(Y.op/(1-er));
    permutation=certification.Mat.fromDouble(a.permutation);
    Rx=certification.Mat.fromDouble(a.Rx);
    sr=ex.J*permutation.'*S+Rx;
    sensitivityResidual=sr.norm;
    se=u(gamma*sensitivityResidual);
    sn=u(S.op+se);
    D2=t(2);
    D3=t(3);
    al=u(2*D2);
    hl=al;
    LR=u(6*D2+2*D3);
    bmin=min(f(a.b));
    tube=d(min([sym(1)/16,h0/(16*hl),1/(16*gamma*LR),bmin/16]));
    X=d(tube/(4*max(sym(1),sn)));
    contraction=u(gamma*LR*tube);
    assert(isAlways(contraction<=sym(1)/16));
    L=u(sn/(1-contraction));
    gammaBranch=u(gamma/(1-contraction));
    branch2=u(gammaBranch*LR*L^2);
    cb=u(branch2/2);
    assert(isAlways(sn*X+gamma*LR*tube^2/2<tube/2));
    b=struct('h0',h0,'Hnorm',H.op,'A0norm',ex.A.op,'Gnorm',sym(2),'aLip',al,'hLip',hl, ...
        'LR',LR,'gamma',gamma,'inverseResidual',er,'sensitivityResidual',sensitivityResidual, ...
        'sensitivityError',se,'sensitivityNorm',sn,'R',tube,'X',X,'contraction',contraction, ...
        'Lstar',L,'branchInverse',gammaBranch,'branchSecond',branch2,'cb',cb,'bmin',bmin, ...
        'g1',g1,'g2',g2,'g3',g3,'fu',fu,'D1',t(1),'D2',D2,'D3',D3,'jetHistory',{jetHistory});
    function out=rhs(v)
        first=v(1)+1;
        out=[u(g1*first),u(g2*first^2+g1*v(2)),u(g3*first^3+3*g2*first*v(2)+g1*v(3))];
    end
end
