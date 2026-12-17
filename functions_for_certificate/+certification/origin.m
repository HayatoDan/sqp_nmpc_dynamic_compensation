function exact=origin(cfg,Hobjective,G,explicit)
    D=nmpc.dimensions(cfg.N);
    %ORIGIN 実source係数から原点RK4/射撃KKTを厳密に再構成。旧数値Aを読まない。
    if nargin<4

        explicit=false;
    end
    f=@certification.f;
    M=@certification.Mat.fromSym;
    sx=f(cfg.Sx(1,1));
    sv=f(cfg.Sx(2,2));
    p=cfg.physical;
    mass=f(p.m);
    length=f(p.l);
    damping=f(p.b);
    gravity=f(p.g);
    Ap=M([0,sv/sx,0;gravity*sx/(length*sv),-damping/(mass*length^2),f(cfg.su)/(mass*length^2*sv);0,0,0]);
    I=certification.Mat.eye(3);
    if explicit
        k1=Ap;
        k2=Ap*(I+k1.scale(f(cfg.delta)/2));
        k3=Ap*(I+k2.scale(f(cfg.delta)/2));
        k4=Ap*(I+k3.scale(f(cfg.delta)));
        weighted=k1+k2.scale(2)+k3.scale(2)+k4;
        T=I+weighted.scale(f(cfg.delta)/6);
    else
        T=I;
        power=I;
        for j=1:4
            power=power*Ap;
            T=T+power.scale(f(cfg.delta)^j/factorial(sym(j)));
        end
    end
    disc=T.reduced;
    C=sym(zeros(D.e,D.n));
    C(1:2,1:2)=sym(eye(2));
    dd=disc.exact;
    for k=1:cfg.N
        C(2*k+(1:2),2*k+(1:2))=sym(eye(2));
        C(2*k+(1:2),2*(k-1)+(1:2))=-dd(1:2,1:2);
        C(2*k+(1:2),D.e+k)=-dd(1:2,3);
    end
    A=M(C);
    H=certification.Mat.fromDouble(Hobjective);
    G=certification.Mat.fromDouble(G);
    Z=@certification.Mat.zeros;
    stack=@certification.Mat.stack;
    J=stack({stack({H,A.',G.'},2),stack({A,Z(D.e,D.e),Z(D.e,D.g)},2), ...
        stack({Z(D.g,D.n),Z(D.g,D.e),certification.Mat.eye(D.g)},2)},1);
    exact=struct('J',J,'A',A,'H',H,'G',G,'Ap',Ap,'disc',disc);
end
