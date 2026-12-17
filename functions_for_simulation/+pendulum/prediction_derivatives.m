function [y,D,T]=prediction_derivatives(x,u,cfg)
    %PREDICTION_DERIVATIVES 一回だけの古典RK4。予測入力uはこのdelta中だけ一定。
    % D(output,[x1,x2,u],case)、T(output,argument,argument,case)。
    % 4つの傾斜と同じグラフへ連鎖律を適用する。実プラントODE45とは別。
    n=size(x,2);
    y=x;
    D=repmat([eye(2),zeros(2,1)],1,1,n);
    T=zeros(2,3,3,n);
    [a,A,AA]=rhs(y,D,T,u,cfg);
    [b,B,BB]=rhs(y+cfg.delta*a/2,D+cfg.delta*A/2,T+cfg.delta*AA/2,u,cfg);
    [c,C,CC]=rhs(y+cfg.delta*b/2,D+cfg.delta*B/2,T+cfg.delta*BB/2,u,cfg);
    [d,E,EE]=rhs(y+cfg.delta*c,D+cfg.delta*C,T+cfg.delta*CC,u,cfg);
    y=y+cfg.delta*(a+2*b+2*c+d)/6;
    D=D+cfg.delta*(A+2*B+2*C+E)/6;
    T=T+cfg.delta*(AA+2*BB+2*CC+EE)/6;
end
function [f,V,W] = rhs(y,D,T,u,cfg)
    % 物理モデルの正規化右辺と、その連鎖律。数値差分ではない。
    p = cfg.physical;
    s = cfg.Sx(1,1);
    gravity = p.g/p.l;
    damping = p.b/(p.m*p.l^2);
    sv=cfg.Sx(2,2);
    gain = cfg.su/(p.m*p.l^2*sv);
    f = pendulum.scaled_dynamics(y,u,cfg);
    n = size(y,2);
    first = reshape(gravity*s*cos(s*y(1,:))/sv,1,1,n);
    second = reshape(-gravity*s^2*sin(s*y(1,:))/sv,1,1,1,n);
    V = zeros(size(D));
    V(1,:,:) = sv*D(2,:,:)/s;
    V(2,:,:) = first.*D(1,:,:)-damping*D(2,:,:);
    V(2,3,:) = V(2,3,:)+gain;
    W = zeros(size(T));
    W(1,:,:,:) = sv*T(2,:,:,:)/s;
    W(2,:,:,:) = reshape(first,1,1,1,n).*T(1,:,:,:)-damping*T(2,:,:,:);
    for i = 1:3
        for j = 1:3
            W(2,i,j,:) = W(2,i,j,:)+second.*reshape(D(1,i,:).*D(1,j,:),1,1,1,n);
        end
    end
end
