function dx = dynamics(x,u,cfg)
    %DYNAMICS Physical torque pendulum; theta=0 is upright.
    % 【実プラントの数理モデル】入力xは物理状態X=[theta(rad);omega(rad/s)]。
    % uは物理トルク[N m]。theta=0が上向きの不安定な平衡点。
    % theta_dot = omega
    % omega_dot = (g/l)*sin(theta) - b/(m*l^2)*omega + u/(m*l^2)
    % 質点m=.5kg、回転中心からの距離l=.5m、粘性b=.05、g=9.81。
    % 正規化座標から呼ぶときはscaled_dynamics.mを通す。
    p = cfg.physical;
    dx = [x(2,:);p.g/p.l*sin(x(1,:))-p.b/(p.m*p.l^2)*x(2,:)+u/(p.m*p.l^2)];
end
