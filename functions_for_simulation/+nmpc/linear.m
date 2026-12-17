function lin=linear(c,s,method)
    %LINEAR Full origin maps,producerCholeskypropagation/reviewerQRgeometric sum.
    if nargin<3
        method='primary';
    end
    n=c.n;
    g=c.g;
    e=c.e;
    p=c.p;
    w=c.w;
    rho=s.rhoADMM;
    q=nmpc.assemble(c.q0,c);
    H=full(q.H);
    G=full(q.G);
    A=full(q.A);
    K=H+rho*(G.'*G+A.'*A);
    if strcmp(method,'primary')
        [wn,tr]=nmpc.solve(q,c.wstar,c,s);
        assert(isequal(wn,c.wstar)&&all(tr.preprojection>0,'all'),'nmpc:Equilibrium','Origin not fixed smooth point');
        R=tr.R;
        U=R\(R.'\eye(n));
    else
        [Q,R]=qr(K,0);
        U=R\Q.';
    end
    Z=[eye(n),zeros(n,p-n+2)];
    X=[zeros(2,p),eye(2)];
    Rx=[-eye(2);zeros(e-2,2)];
    Vq=-U*(H*Z+rho*G.'*G*Z+rho*A.'*(A*Z+Rx*X));
    Vw=[zeros(n),-rho*U*G.',-rho*U*G.',-rho*U*A.'];
    L=[Vw;-G*Vw-[zeros(g,n+g),eye(g),zeros(g,e)];zeros(g,w);A*Vw+[zeros(e,n+2*g),eye(e)]];
    B=[Vq;-G*Vq-G*Z;zeros(g,p+2);A*Vq+A*Z+Rx*X];
    if strcmp(method,'primary')
        Wq=zeros(w,p+2);
        Ww=eye(w);
        for j=1:s.admmIterations
            Wq=L*Wq+B;
            Ww=L*Ww;
        end
    else
        Ww=L^s.admmIterations;
        Wq=zeros(w,p+2);
        power=eye(w);
        for j=1:s.admmIterations
            Wq=Wq+power*B;
            power=L*power;
        end;
    end
    C=zeros(p,w);
    C(1:n,c.iz)=eye(n);
    C(n+(1:g),c.ig)=rho*eye(g);
    C(n+g+(1:e),c.ih)=rho*eye(e);
    D=zeros(p,p+2);
    D(n+1:p,n+1:p)=-eye(p-n);
    lin=struct('Wq',Wq,'Ww',Ww,'Dq',D+C*Wq,'Dw',C*Ww,'L',L,'B',B,'rcond',rcond(K),'minProjection',min(c.m.b));
end
