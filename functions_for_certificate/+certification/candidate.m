function candidate=candidate(c,s)
    D=nmpc.dimensions(s.N);
    %CANDIDATE 新しいsource Jacobianと新しいStein witness。旧P/Jを入力しない。
    [J,info]=nmpc.jacobian(c,s);
    assert(size(J,1)==D.aug&&max(abs(eig(J)))<1,'certification:Candidate','A source proof requires a stored-Schur candidate');

    P=eye(D.aug);
    B=J;
    for k=1:32
        P=P+B.'*P*B;
        B=B*B;
        assert(all(isfinite(P),'all')&&all(isfinite(B),'all'),'certification:Stein','Nonfinite witness calculation');
    end

    P=(P+P.')/2;
    R=chol(P);
    X=R\eye(D.aug);

    q=nmpc.assemble(c.q0,c);
    candidate=struct('Js',J,'P',P,'R',R,'X',X,'S',c.S,'Y0',c.J0\eye(D.p),'J0',c.J0,'Rx',c.Rx, ...
        'Hobjective',full(c.m.Hobjective),'A0',full(q.A),'G',full(q.G),'b',c.m.b,'rho',s.rhoADMM,'tau',s.tauS, ...
        'cfg',s,'dimensions',D,'permutation',c.P,'Cu',c.Cu,'wstar',c.wstar, ...
        'jacobianInfo',info,'source',portable.source_info, ...
        'coefficientInterpretation','Stored binary coefficients as exact real constants;source divisions exact;specified Alpha coordinates');
end
