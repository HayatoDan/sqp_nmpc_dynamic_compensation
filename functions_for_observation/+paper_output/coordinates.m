function t=coordinates(c)
    % Physical = T * implementation. Multipliers are covectors.
    cfg=c.m.cfg;
    t.x=cfg.Sx;
    t.h=kron(eye(cfg.N+1),t.x);
    t.z=blkdiag(t.h,cfg.su*eye(cfg.N));
    t.g=blkdiag(t.z,t.z);
    t.p=blkdiag(t.z,inv(t.g).',inv(t.h).');
    t.w=blkdiag(t.z,t.g,t.g,t.h);
    t.Wz=inv(t.z*t.z.');
    t.Wg=inv(t.g*t.g.');
    t.Wh=inv(t.h*t.h.');
    t.Cu=cfg.su*c.Cu/t.p;
    t.Pf=(t.x.'\c.m.Pf)/t.x;
end
