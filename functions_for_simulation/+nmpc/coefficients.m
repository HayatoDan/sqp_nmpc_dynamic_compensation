function [q,d,info]=coefficients(sample,c)
    q=nmpc.assemble(sample,c);
    n=c.n;
    g=c.g;
    e=c.e;
    p=c.p;
    d=struct('H',zeros(n,n,p+2),'A',zeros(e,n,p+2),'c',zeros(n,p+2),'g',zeros(g,p+2),'h',zeros(e,p+2));
    d.c(:,1:n)=full(c.m.Hobjective);
    d.g(:,1:n)=full(c.m.G);
    d.h(:,1:n)=full(q.A);
    d.h(1:2,p+(1:2))=-eye(2);
    z=sample.p(1:n);
    mu=sample.p(n+g+(1:e));
    jet=0;
    third=0;
    for k=1:c.m.cfg.N
        ids=[c.m.stateIndex(:,k);c.m.inputIndex(k)];
        rows=2*k+(1:2);
        [~,D,T,U]=derivatives.prediction3(z(c.m.stateIndex(:,k)),z(c.m.inputIndex(k)),c.m.cfg);
        [~,Ds,Ts]=pendulum.prediction_derivatives(z(c.m.stateIndex(:,k)),z(c.m.inputIndex(k)),c.m.cfg);
        jet=max([jet,norm(D-Ds,'fro'),norm(T(:)-Ts(:))]);
        third=max(third,norm(U(:)));
        for j=1:3
            col=ids(j);
            d.A(rows,ids,col)=-reshape(T(:,:,j),2,3);
            d.H(ids,ids,col)=d.H(ids,ids,col)-mu(rows(1))*reshape(U(1,:,:,j),3,3)-mu(rows(2))*reshape(U(2,:,:,j),3,3);
        end
        for out=1:2
            d.H(ids,ids,n+g+rows(out))=-reshape(T(out,:,:),3,3);
        end
    end
    info=struct('sourceJetAgreement',jet,'thirdNorm',third,'Gconstant',true);
end
