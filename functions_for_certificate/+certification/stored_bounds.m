function bounds=stored_bounds(a)
    D=nmpc.dimensions(a.cfg.N);
    %STORED_BOUNDS 表現されたPの正定性/減少を厳密積から検証。残差の小ささだけで判断しない。
    M=@certification.Mat.fromDouble;
    I=certification.Mat.eye(D.aug);
    Js=M(a.Js);
    P=M(a.P);
    R=M(a.R);
    X=M(a.X);
    assert(isequal(P.a,P.a.'));
    inverseResidual=I-R*X;
    er=inverseResidual.op;
    factorResidual=P-R.'*R;
    fr=factorResidual.op;
    assert(isAlways(er<1));
    mp=certification.down(((1-er)/X.op)^2-fr);
    MP=P.op;
    T=P*Js;
    residual=P-Js.'*T-I;
    res=residual.op;
    q=certification.down(1-res);
    BP=T.op;
    assert(isAlways(mp>0)&&isAlways(q>0),'certification:Stored','Strict represented-matrix witness failed');
    bounds=struct('mP',mp,'MP',MP,'qP',q,'BP',BP,'inverseResidual',er,'factorResidual',fr,'steinResidual',res);
end
