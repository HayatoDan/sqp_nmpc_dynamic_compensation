function [y,D,T,U]=prediction3(x,u,cfg)
    %PREDICTION3 一回のRK4の1/2/3階微分を解析的jetで伝播する。
    s=struct('y',x,'D',[eye(2),zeros(2,1)],'T',zeros(2,3,3),'U',zeros(2,3,3,3));
    a=rhs(s,u,cfg);
    b=rhs(add(s,a,cfg.delta/2),u,cfg);
    c=rhs(add(s,b,cfg.delta/2),u,cfg);
    d=rhs(add(s,c,cfg.delta),u,cfg);
    for f={'y','D','T','U'}
        key=f{1};
        s.(key)=s.(key)+cfg.delta*(a.(key)+2*b.(key)+2*c.(key)+d.(key))/6;
    end
    y=s.y;
    D=s.D;
    T=s.T;
    U=s.U;
end
function s=add(s,k,h)
    for f={'y','D','T','U'}
        key=f{1};
        s.(key)=s.(key)+h*k.(key);
    end
end
function k=rhs(s,u,cfg)
    p=cfg.physical;
    sv=cfg.Sx(2,2);
    scale=cfg.Sx(1,1);
    g=p.g/p.l;
    b=p.b/(p.m*p.l^2);
    a1=g*scale*cos(scale*s.y(1))/sv;
    a2=-g*scale^2*sin(scale*s.y(1))/sv;
    a3=-g*scale^3*cos(scale*s.y(1))/sv;
    k.y=pendulum.scaled_dynamics(s.y,u,cfg);
    k.D=[sv*s.D(2,:)/scale;a1*s.D(1,:)-b*s.D(2,:)];
    k.D(2,3)=k.D(2,3)+cfg.su/(p.m*p.l^2*sv);
    k.T=zeros(2,3,3);
    k.U=zeros(2,3,3,3);
    for i=1:3
        for j=1:3
            k.T(1,i,j)=sv*s.T(2,i,j)/scale;
            k.T(2,i,j)=a1*s.T(1,i,j)-b*s.T(2,i,j)+a2*s.D(1,i)*s.D(1,j);
            for l=1:3
                k.U(1,i,j,l)=sv*s.U(2,i,j,l)/scale;
                k.U(2,i,j,l)=a1*s.U(1,i,j,l)-b*s.U(2,i,j,l) ...
                    +a2*(s.T(1,i,j)*s.D(1,l)+s.T(1,i,l)*s.D(1,j)+s.T(1,j,l)*s.D(1,i)) ...
                    +a3*s.D(1,i)*s.D(1,j)*s.D(1,l);
            end
        end
    end
end
