function [vn,dense,info]=flow(v,d,c,s,method)
    %FLOW 旧方向を固定した一区間の「実」連続閉ループ。
    % v=[x;p;chi]、d=旧方向。d一定でもu=Cu*p(t)は一定ではない。
    % primaryが本番ODE45。独立検算だけ解析的p/chiとODE113を使う。
    % 予測用RK4はここでは使わない。MODEL_AND_SIMULATION.md第2/6節。
    if nargin<5

        method='primary';
    end
    p=c.p;
    op=odeset('RelTol',s.integration.RelTol,'AbsTol',s.integration.AbsTol,'MaxStep',s.delta*s.integration.maxStepFraction);
    grid=(0:4)*s.delta/4;
    alphaD=s.alpha(end);
    % 通常の数値シミュレーション経路。state x,p,chiを同時に積分。
    if strcmp(method,'primary')
        sol=ode45(@(~,z)rhs(z),[0,s.delta],v,op);
        dense=deval(sol,grid);
        all=sol.y;
        times=sol.x;
    else
        p0=v(2+(1:p));
        if strcmp(s.kind,'STATIC')

            ps=@(t)p0+alphaD*d*(t/s.tauS);
            ch=[];
        else

            chi=v(2+p+(1:p));
            a=s.alpha(1)/s.tauS;
            forcedChi=(s.alpha(2)/s.alpha(1))*d;
            I=@(t)-expm1(-a*t)/a;
            ps=@(t)p0+(s.alpha(3)/s.tauS)*(chi*I(t)+forcedChi*(t-I(t)))+(alphaD/s.tauS)*d*t;
            ch=exp(-a*grid).*chi-forcedChi.*expm1(-a*grid);
        end
        sol=ode113(@(t,x)pendulum.scaled_dynamics(x,c.Cu*ps(t),c.m.cfg),[0,s.delta],v(1:2),op);
        dense=[deval(sol,grid);ps(grid);ch];
        all=[sol.y;ps(sol.x)];
        times=sol.x;
    end
    % 保存格子以外に、ODE内部accepted点でも物理制約marginを調べる。
    vn=dense(:,end);
    physical=c.m.cfg.Sx*all(1:2,:);
    u=c.m.cfg.su*c.Cu*all(2+(1:p),:);
    margins=min([c.m.cfg.physicalStateLimits-abs(physical);c.m.cfg.physicalInputLimit-abs(u)],[],1);
    bad=find(margins<=0,1);
    info=struct('physicalMargin',min(margins),'firstInvalidTime',NaN,'firstInvalidState',[]);
    if ~isempty(bad)

        info.firstInvalidTime=times(bad);
        info.firstInvalidState=all(:,bad);
    end
    info.acceptedTime=times;
    info.acceptedState=all;
    % 以下のRHSはTask216と同一。観測用のaccepted点を上で公開しただけ。
    function dv=rhs(z)
        fx=pendulum.scaled_dynamics(z(1:2),c.Cu*z(2+(1:p)),c.m.cfg);
        if strcmp(s.kind,'STATIC')

            dv=[fx;alphaD*d/s.tauS];
        else

            chi=z(2+p+(1:p));
            dv=[fx;(s.alpha(3)*chi+alphaD*d)/s.tauS;(-s.alpha(1)*chi+s.alpha(2)*d)/s.tauS];
        end
    end
end
