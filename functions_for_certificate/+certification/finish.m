function certificate=finish(a,b,stored,bridge,joint,full)
    %FINISH 同じ共通領域上の二次剰余→厳密減少→不変楕円体→inter-sample減衰。
    u=@certification.up;
    d=@certification.down;
    f=@certification.f;
    tau=f(a.tau);
    coeff=f(a.cfg.alpha);
    ratio=abs(coeff(2)/coeff(1));
    P0=b.Lstar+1;
    Pg=u(P0+(abs(coeff(3))*max(sym(1),ratio)+abs(coeff(4)))*f(a.cfg.delta)/tau);
    Cg=1+ratio; % 安定なchi(t)の二つの初期成分のconvex blendをsum normで覆う。
    assert(isAlways(b.g1*f(a.cfg.delta)<1),'certification:Flow','Declared held-flow Gronwall bound unavailable');
    Ex=u(1/(1-b.g1*f(a.cfg.delta)));
    Xg=u(Ex*(1+b.fu*f(a.cfg.delta)*Pg));
    cI=u(Xg+Pg+b.Lstar*Xg+Cg);
    caps=[full.caps,b.X/Xg,b.R/Pg,joint.r32/(b.Lstar+3),sym(1)/16];
    rdomain=d(min(caps)/2);
    Cx=u(f(a.cfg.delta)*Ex*(b.fu*b.cb+b.g2*Xg^2/2));
    Cy=u((1+b.Lstar)*Cx+b.cb*(1+Xg^2));
    readoutGain=max(sym(1),f(a.rho));
    CR=u(Cy+(1+readoutGain)*full.E+b.cb);
    rhoF=d(min([b.X,b.R/(b.Lstar+1),sym(1)])/2);
    assert(isAlways(cI*rdomain<rhoF),'certification:CommonDomain','Held flow leaves declared y-domain');
    eps=bridge.epsilonJ;
    loss=2*stored.BP*eps+stored.MP*eps^2;
    certificate=struct('status','NO_POSITIVE_RADIUS_CERTIFICATE','firstFailedGate','SOURCE_STRICT_DECREMENT', ...
        'rDomain',rdomain,'CR',CR,'cI',cI,'plantGain',Xg,'optimizerGain',Pg,'compensatorGain',Cg, ...
        'rhoF',rhoF,'epsilonJ',eps,'stored',stored,'scope','Smooth real-arithmetic source only;not online binary64/noise/hardware');
    if ~isAlways(stored.qP>loss)

        certificate.qSource=sym(0);
        return;
    end
    qs=d(stored.qP-loss);
    target=qs/2;
    available=stored.qP-target;
    limit=d(available/(stored.BP+certification.sqrt_up(stored.BP^2+stored.MP*available)));
    assert(isAlways(limit>eps));
    rc=d(min([rdomain,(limit-eps)/CR])/2);
    kappa=u(eps+CR*rc);
    qe=d(stored.qP-2*stored.BP*kappa-stored.MP*kappa^2);
    assert(isAlways(qe>=target)&&isAlways(qe>0));
    ellipsoidLevel=d(stored.mP*rc^2/4);
    [~,outer]=certification.sqrt_bounds(ellipsoidLevel/stored.mP);
    [inner,~]=certification.sqrt_bounds(ellipsoidLevel/stored.MP);
    assert(isAlways(inner>0)&&isAlways(inner<=outer)&&isAlways(outer<rc)&&isAlways(rc<rdomain));
    theta=u(1-qe/stored.MP);
    assert(isAlways(theta>0)&&isAlways(theta<1));
    rate=d((1-theta)/(2*f(a.cfg.delta)));
    [rootTheta,~]=certification.sqrt_bounds(theta);
    prefactor=u((cI+certification.sqrt_up(sym(2)))*certification.sqrt_up(stored.MP/stored.mP)/rootTheta);
    certificate.status='FULL_POSITIVE_RADIUS_REAL_SOURCE_CERTIFICATE';
    certificate.firstFailedGate='NONE';
    certificate.qSource=qs;
    certificate.rCert=rc;
    certificate.ellipsoidLevel=ellipsoidLevel;
    certificate.qEff=qe;
    certificate.theta=theta;
    certificate.innerRadius=inner;
    certificate.outerRadius=outer;
    certificate.physicalDecayRateLower=rate;
    certificate.intersamplePrefactor=prefactor;
    certificate.kappa=kappa;
    certificate.kappaLimit=limit;
end
