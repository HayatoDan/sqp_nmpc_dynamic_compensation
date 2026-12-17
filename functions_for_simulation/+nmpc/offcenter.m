function check=offcenter(c,s)
    %OFFCENTER All q/w columns;actualH/Avariation,fullfiniteADMMreadout.
    sample=c.q0;
    sample.p([1,2,3,c.m.inputIndex(1),c.p-c.e+3])=[1e-3;-7e-4;5e-4;4e-4;2e-3];
    sample.x=[2e-4;-1e-4];
    w=c.wstar+(1:c.w).'*1e-7;
    lin=nmpc.derivative(sample,w,c,s);
    q=nmpc.assemble(sample,c);
    origin=nmpc.assemble(c.q0,c);
    D=zeros(c.w,c.p+2+c.w);
    Dr=zeros(c.p,size(D,2));
    coefficient=0;
    for k=1:size(D,2)
        pp=sample;
        wp=w;
        h=1e-25;
        if k<=c.p
            pp.p(k)=pp.p(k)+1i*h;
        elseif k<=c.p+2
            pp.x(k-c.p)=pp.x(k-c.p)+1i*h;
        else
            wp(k-c.p-2)=wp(k-c.p-2)+1i*h;
        end
        [terminal,direction]=nmpc.independent_solver(pp,wp,c,s);
        D(:,k)=imag(terminal)/h;
        Dr(:,k)=imag(direction)/h;
        if k<=c.p+2
            qp=nmpc.assemble(pp,c);
            for name={'H','A','c','g','h'}
                a=imag(qp.(name{1}))/h;
                b=lin.coefficients.(name{1});
                if ismember(name{1},{'H','A'}),b=b(:,:,k);
                else,b=b(:,k);
                end;
                coefficient=max(coefficient,norm(a-b,'fro')/max(1,norm(a,'fro')));
            end
        end
    end
    [~,~,states]=nmpc.independent_solver(sample,w,c,s);
    row=struct('modelKey',nmpc.key(s),'N',s.N,'rho',s.rhoADMM,'m',s.admmIterations,'coefficientError',coefficient, ...
        'jointError',norm(D-lin.joint,'fro')/max(1,norm(D,'fro')),'readoutError',norm(Dr-lin.directionJoint,'fro')/max(1,norm(Dr,'fro')), ...
        'statesError',norm(states-lin.trace.states,'fro')/max(1,norm(states,'fro')),'Hvariation',norm(q.H-origin.H,'fro'),'Avariation',norm(q.A-origin.A,'fro'), ...
        'projectionMinimum',min(lin.trace.preprojection,[],'all'),'jetError',lin.info.sourceJetAgreement);
    row.passed=coefficient<=1e-8&&row.jointError<=1e-8&&row.readoutError<=1e-8&&row.statesError<=1e-10&&row.Hvariation>0&&row.Avariation>0;
    check=struct('row',row,'sample',sample,'warm',w,'lin',lin,'independentJoint',D,'independentReadout',Dr,'independentStates',states,'q',q);
end
