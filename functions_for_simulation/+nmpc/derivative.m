function lin=derivative(sample,w,c,s)
    %DERIVATIVE Differentiate all source-dependent solved equations andreadout.
    [q,dq,ci]=nmpc.coefficients(sample,c);
    [terminal,tr]=nmpc.solve(q,w,c,s);
    p=c.p;
    wsize=c.w;
    D=[zeros(wsize,p+2),eye(wsize)];
    pad=@(a)[a,zeros(size(a,1),wsize)];
    G=q.G;
    A=q.A;
    rho=s.rhoADMM;
    R=tr.R;
    for j=1:s.admmIterations
        old=tr.states(:,j);
        v=tr.states(c.iz,j+1);
        rhs=-pad(dq.c)-rho*G.'*(pad(dq.g)+D(c.is,:)+D(c.ig,:))-rho*A.'*(pad(dq.h)+D(c.ih,:));
        extra=zeros(c.e,p+2);
        for k=1:p+2
            a=dq.A(:,:,k);
            h=dq.H(:,:,k);
            rhs(:,k)=rhs(:,k)-h*v-rho*(a.'*A+A.'*a)*v-rho*a.'*(q.h+old(c.ih));
            extra(:,k)=a*v;
        end
        dv=R\(R.'\rhs);
        assert(all(tr.preprojection(:,j)>0),'nmpc:Branch','Projection not strictly interior forderivative');
        ds=-G*dv-pad(dq.g)-D(c.ig,:);
        dug=D(c.ig,:)+G*dv+pad(dq.g)+ds;
        duh=D(c.ih,:)+A*dv+pad(dq.h)+pad(extra);
        D=[dv;ds;dug;duh];
    end
    C=zeros(p,wsize);
    C(c.iz,c.iz)=eye(c.n);
    C(c.n+(1:c.g),c.ig)=rho*eye(c.g);
    C(c.n+c.g+(1:c.e),c.ih)=rho*eye(c.e);
    E=zeros(p,p+2+wsize);
    E(c.n+1:p,c.n+1:p)=-eye(p-c.n);
    lin=struct('joint',D,'directionJoint',C*D+E,'terminal',terminal,'trace',tr,'coefficients',dq,'info',ci);
end
