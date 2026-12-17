function dx = scaled_dynamics(x,u,cfg)
    %SCALED_DYNAMICS Fixed physical-to-scaled coordinate transformation.
    % 実物理状態X=Sx*x、Sx=diag(.2,1)。実トルクU=su*u、su=1。
    % この関数のxは正規化状態なので、x1=1はtheta=.2radを意味する。
    % 論文用の図・動画では必ず物理単位へ戻す。
    dx = cfg.Sx\pendulum.dynamics(cfg.Sx*x,cfg.su*u,cfg);
end
