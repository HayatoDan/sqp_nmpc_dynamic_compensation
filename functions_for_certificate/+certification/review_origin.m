function ex=review_origin(a)
    D=nmpc.dimensions(a.cfg.N);
    %REVIEW_ORIGIN 独立reader:明示的な4段RK4を行列変分方程式に適用する。
    f=@certification.f;
    M=@certification.Mat.fromSym;
    stack=@certification.Mat.stack;
    zero=@certification.Mat.zeros;
    cfg=a.cfg;
    p=cfg.physical;
    sx=f(cfg.Sx(1,1));
    sv=f(cfg.Sx(2,2));
    F=M([0,sv/sx,0;f(p.g)*sx/(f(p.l)*sv),-f(p.b)/(f(p.m)*f(p.l)^2), ...
        f(cfg.su)/(f(p.m)*f(p.l)^2*sv);0,0,0]);
    R=certification.Mat.eye(3);
    first=F*R;
    second=F*(R+first.scale(f(cfg.delta)/2));
    third=F*(R+second.scale(f(cfg.delta)/2));
    fourth=F*(R+third.scale(f(cfg.delta)));
    increment=first+second.scale(2)+third.scale(2)+fourth;
    R=R+increment.scale(f(cfg.delta)/6);
    R=R.reduced;
    values=R.exact;
    C=sym(zeros(D.e,D.n));
    C(1:2,1:2)=sym(eye(2));
    for stage=1:cfg.N
        row=2*stage+(1:2);
        C(row,2*stage+(1:2))=sym(eye(2));
        C(row,2*stage-2+(1:2))=-values(1:2,1:2);
        C(row,D.e+stage)=-values(1:2,3);
    end
    A=M(C);
    H=certification.Mat.fromDouble(a.Hobjective);
    G=certification.Mat.fromDouble(a.G);
    J=stack({stack({H,A.',G.'},2),stack({A,zero(D.e,D.e),zero(D.e,D.g)},2), ...
        stack({zero(D.g,D.n),zero(D.g,D.e),certification.Mat.eye(D.g)},2)},1);
    minor=A.exact;
    assert(isequal(diag(minor(:,1:D.e)),sym(ones(D.e,1)))&&isequal(triu(minor(:,1:D.e),1),sym(zeros(D.e))));
    ex=struct('J',J,'A',A,'H',H,'G',G,'Ap',F,'disc',R);
end
