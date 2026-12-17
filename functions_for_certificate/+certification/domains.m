function result=domains(a,b,Pgain,remainder)
    %DOMAINS 各stageでSPD/射影の領域を先に保証してから32段の剰余を伝播。
    u=@certification.up;
    d=@certification.down;
    rho=certification.f(a.rho);
    R0=b.R;
    a0=b.A0norm;
    ab=u(a0+b.aLip*R0);
    hlow=d(b.h0-b.hLip*R0);
    assert(isAlways(hlow>0));
    ki=u(1/(hlow+2*rho));
    D=sym(1);
    E=sym(0);
    caps=[R0/Pgain,b.X,sym(1)/16];
    stages=cell(1,a.cfg.admmIterations);
    Kupper=u(b.Hnorm+b.hLip*R0+rho*(2+ab^2));
    dimensions=nmpc.dimensions(a.cfg.N);
    rcondLower=d(1/(dimensions.n*Kupper*ki));
    assert(isAlways(rcondLower>sym(1)/10^14));
    cp=u(b.Hnorm+rho*b.Gnorm^2+rho*a0^2);
    cw=u(rho*(2*b.Gnorm+a0));
    Lk=u(b.hLip+rho*(2*a0*b.aLip+b.aLip^2*R0));
    for j=1:a.cfg.admmIterations
        incoming=D;
        ein=E;
        V=u(ki*(b.Hnorm*Pgain+rho*b.Gnorm*(b.Gnorm*Pgain+2*D)+rho*ab*(ab*Pgain+1+D)));
        proj=u(b.Gnorm*(V+Pgain)+D);
        cap=d(b.bmin/(2*proj));
        caps(end+1)=cap; %#ok<AGROW>
        % このcapより小さいとき全射影引数>bmin/2。ここからug_new=0を使える。
        D=u(V+proj+incoming+ab*V+ab*Pgain+1);
        caps(end+1)=1/D; %#ok<AGROW>
        if remainder
            rhs2=u(rho*(b.aLip*Pgain*(a0*Pgain+1+incoming)+ab*b.D2*Pgain^2));
            vr=u(ki*(cp*b.cb+cw*ein+rhs2+Lk*Pgain*V));
            sr=u(b.Gnorm*(vr+b.cb)+ein);
            hr=u(ein+a0*vr+a0*b.cb+b.aLip*Pgain*V+b.D2*Pgain^2);
            E=u(vr+sr+hr);
        end
        stages{j}=struct('stage',j,'incoming',incoming,'primalGain',V,'preprojectionGain',proj, ...
            'radiusCap',cap,'outgoing',D,'incomingRemainder',ein,'outgoingRemainder',E, ...
            'primalEigenLower',hlow+2*rho,'rcond1Lower',rcondLower);
    end
    radius=d(min(caps)/2);
    assert(isAlways(radius>0));
    result=struct('stages',{stages},'r32',radius,'D',D,'E',E,'ki',ki,'ab',ab,'hlow',hlow,'caps',caps);
end
