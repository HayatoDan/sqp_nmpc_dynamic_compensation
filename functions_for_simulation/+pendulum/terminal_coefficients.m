function [Pf,Kd,design]=terminal_coefficients(cfg,Ad,Bd)
    %TERMINAL_COEFFICIENTS 現モデルの安定化DARE解を毎回設計。保存値/cacheなし。
    % stage costはdelta*(x'*Q*x+R*u^2)。gainはu=-Kd*xの符号。
    if nargin<2
        nx=size(cfg.Q,1);
        [~,D]=pendulum.prediction_derivatives(zeros(nx,1),0,cfg);
        Ad=D(:,1:nx);
        Bd=D(:,nx+1:end);
    end
    assert(exist('idare','file')~=0,'pendulum:MissingControlToolbox', ...
        'Terminal redesign requires Control System Toolbox (idare).');
    Qd=cfg.delta*cfg.Q;
    Rd=cfg.delta*cfg.R;
    [Pf,Kd,poles,info]=idare(Ad,Bd,Qd,Rd,[],[]);
    assert(~isempty(Pf)&&all(isfinite(Pf),'all')&&info.Report==0, ...
        'pendulum:TerminalDesign','idare did not return a reliable stabilizing solution.');
    % 非対称な丸め成分を除き、実際に採用するPfでgain/残差を再評価する。
    Pf=(Pf+Pf.')/2;
    Kd=(Rd+Bd.'*Pf*Bd)\(Bd.'*Pf*Ad);
    residual=Ad.'*Pf*Ad-Pf+Qd-Ad.'*Pf*Bd*Kd;
    scale=max(1,norm(Pf,'fro')+norm(Qd,'fro'));
    [~,flag]=chol(Pf);
    assert(flag==0&&max(abs(eig(Ad-Bd*Kd)))<1&&norm(residual,'fro')/scale<=sqrt(eps), ...
        'pendulum:TerminalDesign','Terminal SPD/stabilizing/DARE residual check failed.');
    design=struct('method','idare','Ad',Ad,'Bd',Bd,'Qd',Qd,'Rd',Rd, ...
        'idareInfo',info,'idarePoles',poles,'relativeResidual',norm(residual,'fro')/scale, ...
        'scope','Local linear predictor design;not a nonlinear NMPC certificate');
end
