function h=held(c,s,method)
    %HELD Direct Alpha coefficients in the channel kernel and full generator.
    if nargin<3
        method='primary';
    end

    p=c.p;
    dynamic=strcmp(s.kind,'DYNAMIC');
    alphaD=s.alpha(end);
    ny=2+p*(1+dynamic);
    nd=ny+p;

    if strcmp(method,'primary')
        small=zeros(4+dynamic);
        small(1:2,1:2)=c.Fx;
        small(1:2,3)=c.Fu;
        if dynamic
            small(3,4)=s.alpha(3)/s.tauS;
            small(3,5)=alphaD/s.tauS;
            small(4,4)=-s.alpha(1)/s.tauS;
            small(4,5)=s.alpha(2)/s.tauS;
        else
            small(3,4)=alphaD/s.tauS;
        end

        K=expm(s.delta*small);
        E=eye(nd);
        E(1:2,1:2)=K(1:2,1:2);
        E(1:2,3:2+p)=K(1:2,3)*c.Cu;
        if dynamic
            E(1:2,3+p:ny)=K(1:2,4)*c.Cu;
            E(1:2,ny+(1:p))=K(1:2,5)*c.Cu;
            E(3:2+p,3+p:ny)=K(3,4)*eye(p);
            E(3:2+p,ny+(1:p))=K(3,5)*eye(p);
            E(3+p:ny,3+p:ny)=K(4,4)*eye(p);
            E(3+p:ny,ny+(1:p))=K(4,5)*eye(p);
        else
            E(1:2,ny+(1:p))=K(1:2,4)*c.Cu;
            E(3:2+p,ny+(1:p))=K(3,4)*eye(p);
        end
    else
        A=zeros(nd);
        A(1:2,1:2)=c.Fx;
        A(1:2,3:2+p)=c.Fu*c.Cu;
        if dynamic
            A(3:2+p,3+p:ny)=s.alpha(3)/s.tauS*eye(p);
            A(3:2+p,ny+(1:p))=alphaD/s.tauS*eye(p);
            A(3+p:ny,3+p:ny)=-s.alpha(1)/s.tauS*eye(p);
            A(3+p:ny,ny+(1:p))=s.alpha(2)/s.tauS*eye(p);
        else
            A(3:2+p,ny+(1:p))=alphaD/s.tauS*eye(p);
        end
        E=expm(A*s.delta);
    end

    T=eye(nd);
    Ti=T;
    T(3:2+p,1:2)=c.S;
    Ti(3:2+p,1:2)=-c.S;
    E=Ti*E*T;

    h=struct('Psi',E(1:ny,1:ny),'Gamma',E(1:ny,ny+(1:p)),'ny',ny,'Sy',[c.S,eye(p),zeros(p,ny-2-p);eye(2),zeros(2,ny-2)]);
end
