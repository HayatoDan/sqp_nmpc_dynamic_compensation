function sc=scenarios(cfg)
    %SCENARIOS 物理初期値の列を、現在の正規化で変換する。
    x=cfg.Sx\cfg.initialConditions;
    sc=repmat(struct('id','','x0',[]),1,size(x,2));
    for k=1:size(x,2)
        sc(k).id=sprintf('P%02d',k);
        sc(k).x0=x(:,k);
    end
end
