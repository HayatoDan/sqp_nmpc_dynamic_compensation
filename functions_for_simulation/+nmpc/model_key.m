function key=model_key(cfg)
    %MODEL_KEY 数学モデルの全選択値をbinary64のbit列で識別する。
    % 表示/観測窓/ODE誤差許容差はrun snapshotに別保存する。
    p=cfg.physical;
    wire=[p.m;p.l;p.b;p.g;cfg.Sx(:);cfg.su;cfg.delta;cfg.N;cfg.Q(:);cfg.R; ...
        cfg.physicalStateLimits(:);cfg.physicalInputLimit];
    % 設計入力とidare/RK4の設計方式を識別する。Pfは派生量であり入力ではない。
    key=qp.hash_bytes([uint8('auto-idare-single-rk4-v1|MODEL|'),reshape(typecast(wire,'uint8'),1,[])]);
end
