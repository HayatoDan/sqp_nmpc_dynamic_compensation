function result=review_held(a,ex,S,b,degree)
    D=nmpc.dimensions(a.cfg.N);
    %REVIEW_HELD 独立なHorner和と191状態の両側KKT変換を使う。
    f=@certification.f;
    Z=@certification.Mat.zeros;
    I=@certification.Mat.eye;
    M=@certification.Mat.fromSym;
    stack=@certification.Mat.stack;
    tau=f(a.tau);
    coefficients=f(a.cfg.alpha);
    F=ex.Ap.sub(1:2,1:2);
    B=ex.Ap.sub(1:2,3);
    generator=stack({stack({F,B,Z(2,2)},2),M([0,0,0,coefficients(3)/tau,coefficients(4)/tau;0,0,0,-coefficients(1)/tau,coefficients(2)/tau;0,0,0,0,0])},1);
    Q=generator.scale(f(a.cfg.delta));
    E=I(5);
    for k=degree:-1:1
        multiply=Q*E;
        E=I(5)+multiply.scale(sym(1)/k);
        E=E.reduced;
    end
    v=E.exact;
    cu=certification.Mat.fromDouble(a.Cu);
    eye63=I(D.p);
    lift=stack({ ...
        stack({E.sub(1:2,1:2),E.sub(1:2,3)*cu,E.sub(1:2,4)*cu,E.sub(1:2,5)*cu},2), ...
        stack({Z(D.p,2),eye63,eye63.scale(v(3,4)),eye63.scale(v(3,5))},2), ...
        stack({Z(D.p,(D.p+2)),eye63.scale(v(4,4)),eye63.scale(v(4,5))},2), ...
        stack({Z(D.p,D.ny),eye63},2)},1);
    transform=stack({Z(2,D.nd),stack({S,Z(D.p,(D.nd-2))},2),Z((2*D.p),D.nd)},1);
    left=I(D.nd)-transform;
    right=I(D.nd)+transform;
    transformed=left*lift*right;
    held=stack({transformed.sub(1:D.ny,1:D.ny),Z(D.ny,D.w),transformed.sub(1:D.ny,(D.ny+(1:D.p)))},2);
    alpha=Q.op;
    tail=certification.up(alpha^(degree+1)/(factorial(sym(degree+1))*(1-alpha/(degree+2))));
    assert(isAlways(alpha<degree+2));
    tn=certification.up(1+b.sensitivityNorm+b.sensitivityError);
    en=certification.up(D.nd*E.op);
    error=certification.up(D.nd*tail*tn^2+b.sensitivityError*en*(2*tn+b.sensitivityError));
    result=struct('held',held,'error',error,'alpha',alpha,'tail',tail);
end
