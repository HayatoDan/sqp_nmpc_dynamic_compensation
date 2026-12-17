function [terminal,direction,states,pre]=independent_solver(sample,w,c,s)
    %INDEPENDENT_SOLVER Canonical source, fresh QR inverse action,Moreau dual.
    a=pendulum.build_exact_qp(c.P.'*sample.p,sample.x,c.m);
    H=full(a.H);
    G=full(a.G);
    A=full(a.C);
    K=H+s.rhoADMM*(G.'*G+A.'*A);
    [Q,R]=qr(K,0);
    states=zeros(c.w,s.admmIterations+1);
    states(:,1)=w;
    pre=zeros(c.g,s.admmIterations);
    for j=1:s.admmIterations
        rhs=-a.g-s.rhoADMM*G.'*(a.h+w(c.is)+w(c.ig))-s.rhoADMM*A.'*(a.c+w(c.ih));
        v=R\(Q'*rhs);
        trial=w(c.ig)+G*v+a.h;
        pre(:,j)=-trial;
        ug=trial;
        ug(real(trial)<0)=0;
        slack=ug-trial;
        w=[v;slack;ug;w(c.ih)+A*v+a.c];
        states(:,j+1)=w;
    end
    terminal=w;
    direction=[w(c.iz);s.rhoADMM*w(c.ig)-sample.p(c.n+(1:c.g));s.rhoADMM*w(c.ih)-sample.p(c.n+c.g+(1:c.e))];
end
