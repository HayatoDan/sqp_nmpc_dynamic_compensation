function model = build_ocp(cfg)
    %BUILD_OCP Scaled nonlinear multiple shooting, including every physical box.
    % 【有限時間最適制御問題の配列化】N=5でzは17成分:
    % z=[x0(2);x1(2);...;x5(2);u0;...;u4]。
    % F=sum_{i=0}^{4}delta*(xi'*Q*xi+R*ui^2)+x5'*Pf*x5。
    % 変数名xi(各予測状態)と、現在状態parameterのxiは文脈で区別する。
    % 等式12本: x0-currentState=0、xi+1-RK4(xi,ui)=0。
    % 不等式34本: ±z<=limits（終端状態も箱内、別の終端集合はない）。
    % source順p=[z;等式乗数;不等式乗数]。ADMM入口で論文順へ置換する。
    model.cfg = cfg;
    model.nz = 2*(cfg.N+1)+cfg.N;
    model.nc = 2*(cfg.N+1);
    model.nh = 2*model.nz;
    model.np = model.nz+model.nc+model.nh;
    model.stateIndex = reshape(1:2*(cfg.N+1),2,[]);
    % N5ではstateIndex=1:12、inputIndex=13:17。Cuはu0を選択する。
    model.inputIndex = 2*(cfg.N+1)+(1:cfg.N);
    model.primalIndex = 1:model.nz;
    model.equalityIndex = model.nz+(1:model.nc);
    model.inequalityIndex = model.nz+model.nc+(1:model.nh);
    [~,D] = pendulum.prediction_derivatives(zeros(2,1),0,cfg);
    % 現予測モデルの原点線形化から、終端LQRを毎回設計する。
    model.Ad = D(:,1:2);
    model.Bd = D(:,3);
    [model.Pf,model.Kd,model.terminalDesign]=pendulum.terminal_coefficients(cfg,model.Ad,model.Bd);
    model.discretePoles = eig(model.Ad-model.Bd*model.Kd);
    model.riccatiResidual = model.Ad'*model.Pf*model.Ad-model.Pf+cfg.delta*cfg.Q ...
        -model.Ad'*model.Pf*model.Bd*((cfg.delta*cfg.R+model.Bd'*model.Pf*model.Bd)\(model.Bd'*model.Pf*model.Ad));
    model.Hobjective = blkdiag(kron(speye(cfg.N),2*cfg.delta*sparse(cfg.Q)), ...
        2*sparse(model.Pf),2*cfg.delta*cfg.R*speye(cfg.N));
    % F=.5*z'*Hobjective*zなので、Hの各ブロックには係数2が付く。
    % 物理箱|theta|<=.5,|omega|<=4,|U|<=1.5を正規化座標へ換算。
    model.limits = [repmat(cfg.Sx\cfg.physicalStateLimits,cfg.N+1,1); ...
        repmat(cfg.physicalInputLimit/cfg.su,cfg.N,1)];
    model.G = [speye(model.nz);-speye(model.nz)];
    model.b = [model.limits;model.limits];
    model.Cu = sparse(1,model.inputIndex(1),1,1,model.np);
    model.Rx = sparse(model.nz+(1:2),1:2,-1,model.np,2);
end
