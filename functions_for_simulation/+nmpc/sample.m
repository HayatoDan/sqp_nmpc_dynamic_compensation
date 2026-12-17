function [packet,tr]=sample(q,c,w,held,t,s)
    %SAMPLE 標本時刻のp,xを固定してE-QPを組み、次周期用packetを作る。
    % ここでは計算結果を現在の連続流に反映しない。
    % readoutは全63成分: [v;rho*ug-lambda_SAMPLE;rho*uh-mu_SAMPLE]。
    % 引く乗数は現在標本の値であり、次境界の値ではない。
    assert(isequal(size(held),[c.p,1])&&isreal(held)&&all(isfinite(held))&&isscalar(t)&&isfinite(t),'nmpc:State','Invalid hold/clock');
    qp=nmpc.assemble(q,c);
    [wn,tr]=nmpc.solve(qp,w,c,s);
    dn=[wn(c.iz);s.rhoADMM*wn(c.ig)-q.p(c.n+(1:c.g));s.rhoADMM*wn(c.ih)-q.p(c.n+c.g+(1:c.e))];
    packet=struct('warmInput',w,'heldInput',held,'warmPending',wn,'directionPending',dn,'sampleTime',t,'releaseTime',t+s.delta,'sample',q,'modelKey',nmpc.key(s));
    tr.qp=qp;
end
