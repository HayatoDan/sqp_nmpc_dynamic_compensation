function init=initialize_state(c,s,sc)
    %INITIALIZE_STATE pstarは初期化・誤差評価だけに用いる。方向は実ADMMで計算。
    x=sc.x0(:);
    [seed,info]=pendulum.solve_branch(x,c.m,c.P.'*c.S*x);
    star=c.P*seed;
    init=struct('x',x,'p',star,'star',star,'w',c.wstar,'held',zeros(c.p,1), ...
        'chi',zeros(c.p*strcmp(s.kind,'DYNAMIC'),1),'referenceInfo',info);
    init.physical=[init.x;init.p;init.chi];
    init.scenario=sc;
end
