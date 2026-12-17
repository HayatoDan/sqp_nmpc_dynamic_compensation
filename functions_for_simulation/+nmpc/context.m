function c=context(cfg)
    %CONTEXT 元NLP・添字・KKT感度を唯一のcfgから構成する。
    paper.check_config(cfg);
    root=portable.root;
    N=cfg.N;
    % 単一deltaとNからmultiple-shooting NLP、制約、コストを組み立てる。
    m=pendulum.build_ocp(cfg);
    n=m.nz;
    g=m.nh;
    e=m.nc;
    p=m.np;
    w=n+2*g+e;
    P=eye(p);
    P=P([m.primalIndex,m.inequalityIndex,m.equalityIndex],:);

    % 中心原点の選択KKT枝を解き、その点で感度を求める。
    [eq,eqInfo]=pendulum.solve_branch(zeros(2,1),m,zeros(p,1));
    [res,J,a]=pendulum.kkt(eq,zeros(2,1),m);
    assert(all(eq==0),'nmpc:UnsupportedEquilibrium','Current centered-origin derivative/proof interface does not support a nonzero selected equilibrium');
    peq=P*eq;
    % 陰関数の感度 dp*/dx=-R_p^{-1}R_x をSQPの変数順へ並べ替える。
    S=P*(-(J\m.Rx));

    phys=cfg.physical;
    % 実プラントの原点線形化を正規化座標へ変換する。
    Fx=cfg.Sx\[0,1;phys.g/phys.l,-phys.b/(phys.m*phys.l^2)]*cfg.Sx;
    Fu=cfg.Sx\[0;1/(phys.m*phys.l^2)]*cfg.su;

    c=struct('root',root,'m',m,'n',n,'g',g,'e',e,'p',p,'w',w,'P',P,'S',full(S),'J0',full(J),'Rx',full(m.Rx),'Fx',Fx,'Fu',Fu, ...
        'Cu',full(m.Cu*P.'),'q0',struct('p',peq,'x',zeros(2,1)),'wstar',[zeros(n,1);-a.h;peq(n+(1:g))/cfg.rhoADMM;peq(n+g+(1:e))/cfg.rhoADMM], ...
        'iz',1:n,'is',n+(1:g),'ig',n+g+(1:g),'ih',n+2*g+(1:e));

    A=full(a.C);
    H=full(a.H);
    Z=null(A);
    HA=H\A.';
    B=A*HA;
    E=[eye(2);zeros(e-2,2)];
    Si=[HA*(B\E);zeros(g,2);-(B\E)];

    facts=struct('N',N,'delta',cfg.delta,'Tpred',N*cfg.delta,'primal',n,'inequality',g,'equality',e,'direction',p,'warm',w, ...
        'staticDimension',2+2*p+w,'dynamicDimension',2+3*p+w,'originResidual',norm(res,inf),'minSlack',min(m.b),'warmNorm',norm(c.wstar), ...
        'LICQminSingular',min(svd(A)),'HminEigen',min(eig(H)),'reducedHminEigen',min(eig(Z.'*H*Z)), ...
        'KKTminSingular',min(svd(full(J))),'KKTinverseResidual',norm(full(J)*(full(J)\eye(p))-eye(p),'fro'), ...
        'sensitivityIndependent',norm(S-Si,'fro')/max(1,norm(Si,'fro')),'sensitivityResidual',norm(full(J)*P.'*S+full(m.Rx),'fro'), ...
        'terminalPfFingerprint',qp.hash_bytes(typecast(m.Pf(:),'uint8')), ...
        'terminalDAREresidual',norm(m.riccatiResidual,'fro'),'firstFeedbackDAREerror',norm(c.Cu*c.S+m.Kd,'fro'), ...
        'source','Canonical single-RK4 predictor and one shared delta');
    assert(n==3*N+2&&g==2*n&&e==2*(N+1)&&p==11*N+8&&w==17*N+12,'nmpc:Source','Dimension formula mismatch');
    assert(facts.originResidual==0&&facts.minSlack>0&&facts.LICQminSingular>0&&facts.reducedHminEigen>0&&facts.KKTminSingular>0&&facts.sensitivityIndependent<=1e-9,'nmpc:Source','Invalid origin regularity');
    c.facts=facts;
    c.modelHash=nmpc.model_key(cfg);
    c.equilibrium=struct('p',peq,'x',zeros(2,1),'rootInfo',eqInfo);
    c.dimensions=nmpc.dimensions(N);
    assert(norm(pendulum.scaled_dynamics(c.equilibrium.x,c.Cu*peq,cfg))==0,'nmpc:Equilibrium','Plant equilibrium test failed');
    [w,d]=nmpc.independent_solver(c.q0,c.wstar,c,cfg);
    assert(norm(w-c.wstar,inf)<=1e-12&&norm(d,inf)<=1e-12,'nmpc:FixedPoint','Constructed raw equilibrium/readout is invalid');

end
