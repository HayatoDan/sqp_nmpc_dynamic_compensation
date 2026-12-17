function result=held_exact(a,ex,S,b,reverse,degree)
    D=nmpc.dimensions(a.cfg.N);
    %HELD_EXACT 5x5保持核を有理Taylor+tailで囲い、全191方向へ持ち上げる。
    if nargin<5

        reverse=false;
    end
    if nargin<6

        degree=160;
    end
    f=@certification.f;
    Z=@certification.Mat.zeros;
    I=@certification.Mat.eye;
    M=@certification.Mat.fromSym;
    stack=@certification.Mat.stack;
    tau=f(a.tau);
    coeff=f(a.cfg.alpha);
    Fx=ex.Ap.sub(1:2,1:2);
    B=ex.Ap.sub(1:2,3);
    small=stack({stack({Fx,B,Z(2,2)},2), ...
        M([0,0,0,coeff(3)/tau,coeff(4)/tau;0,0,0,-coeff(1)/tau,coeff(2)/tau;0,0,0,0,0])},1);
    scaled=small.scale(f(a.cfg.delta));
    if reverse
        E=I(5);
        for k=degree:-1:1
            product=scaled*E;
            E=I(5)+product.scale(sym(1)/k);
            E=E.reduced;
        end
    else
        E=I(5);
        term=I(5);
        for k=1:degree
            term=term*scaled;
            term=term.scale(sym(1)/k);
            term=term.reduced;
            E=E+term;
            E=E.reduced;
        end
    end
    alpha=scaled.op;
    assert(isAlways(alpha<degree+2));
    tail=certification.up(alpha^(degree+1)/factorial(sym(degree+1))/(1-alpha/(degree+2)));
    cu=certification.Mat.fromDouble(a.Cu);
    ec=E.exact;
    exrow=stack({E.sub(1:2,1:2),E.sub(1:2,3)*cu,E.sub(1:2,4)*cu,E.sub(1:2,5)*cu},2);
    eye63=I(D.p);
    ep=stack({Z(D.p,2),eye63,eye63.scale(ec(3,4)),eye63.scale(ec(3,5))},2);
    chi=stack({Z(D.p,(D.p+2)),eye63.scale(ec(4,4)),eye63.scale(ec(4,5))},2);
    T=I(D.nd)+stack({Z(2,D.nd),stack({S,Z(D.p,(D.nd-2))},2),Z((2*D.p),D.nd)},1);
    xx=exrow*T;
    pp=ep*T-S*xx;
    cc=chi*T;
    physical=stack({xx,pp,cc},1);
    held=stack({physical.sub(1:D.ny,1:D.ny),Z(D.ny,D.w),physical.sub(1:D.ny,(D.ny+(1:D.p)))},2);
    tn=certification.up(1+b.sensitivityNorm+b.sensitivityError);
    en=certification.up(D.nd*E.op);
    error=certification.up(D.nd*tail*tn^2+b.sensitivityError*en*(2*tn+b.sensitivityError));
    result=struct('held',held,'tail',tail,'alpha',alpha,'error',error, ...
        'degree',degree,'transformNorm',tn);
end
