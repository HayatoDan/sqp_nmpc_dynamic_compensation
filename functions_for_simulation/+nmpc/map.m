function [F,info]=map(nu,c,s,method)
    %MAP 実非線形一周期map。前の方向だけがflowに作用する。
    if nargin<4
        method='primary';
    end
    ny=2+c.p*(1+strcmp(s.kind,'DYNAMIC'));
    x=nu(1:2);
    ep=nu(2+(1:c.p));
    [old,ri]=pendulum.solve_branch(x,c.m,c.P.'*c.S*x);
    p0=c.P*old+ep;
    v=[x;p0;nu(3+c.p:ny)];
    sample=struct('p',p0,'x',x);
    w=c.wstar+nu(ny+(1:c.w));
    held=nu(ny+c.w+(1:c.p));
    if strcmp(method,'primary')
        [packet,tr]=nmpc.sample(sample,c,w,held,0,s);
        [wn,dn,ok]=nmpc.release(packet,s.delta);
        assert(ok);
        pre=tr.preprojection;
    else
        [wn,dn,~,pre]=nmpc.independent_solver(sample,w,c,s);
    end
    [vend,~,fi]=nmpc.flow(v,held,c,s,method);
    [star,re]=pendulum.solve_branch(vend(1:2),c.m,c.P.'*c.S*vend(1:2));
    F=[vend(1:2);vend(2+(1:c.p))-c.P*star;vend(3+c.p:ny);wn-c.wstar;dn];
    info=struct('projectionMinimum',min(pre,[],'all'),'referenceMargin',min(ri.inactiveMargin,re.inactiveMargin), ...
        'rootResidual',max(ri.residual,re.residual),'physicalMargin',fi.physicalMargin);
end
