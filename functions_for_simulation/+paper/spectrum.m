% 完全行列のスペクトルは数値的Schur判定であり、非線形証明とは区別する。
function record=spectrum(c,s,cfg)
    %MATRIX_CASE 全225/288成分のJacobianと独立なQR/保持流/スペクトル検査。
    [J,info]=nmpc.jacobian(c,s,'primary');
    [Jr,independentInfo]=nmpc.jacobian(c,s,'independent');
    [V,E,W]=eig(J);
    lambda=diag(E);
    [U,Ts]=schur(J.','complex');
    independentLambda=diag(Ts);
    [radius,index]=max(abs(lambda));
    radiusIndependent=max(abs(independentLambda));
    condition=norm(V(:,index))*norm(W(:,index))/abs(W(:,index)'*V(:,index));
    residual=norm(J*V-V*E,'fro')/max(1,norm(J,'fro')*norm(V,'fro'));
    schurResidual=norm(J.'*U-U*Ts,'fro')/max(1,norm(J,'fro'));
    budget=max([1e-9,10*abs(radius-radiusIndependent),100*eps*norm(J,2)*condition]);
    classification='INCONCLUSIVE';
    if radius+budget<1

        classification='SCHUR_NUMERICAL';
    elseif radius-budget>1

        classification='NON_SCHUR_NUMERICAL';
    end
    setDistance=max([max(min(abs(lambda-independentLambda.'),[],1)),max(min(abs(lambda-independentLambda.'),[],2))]);
    validation=struct('matrixError',norm(J-Jr,'fro')/max(1,norm(Jr,'fro')),'wholeMapError',NaN,'passed',true);
    offcenter=struct;
    offcenterWhole=struct;
    if cfg.fullValidation
        validation=nmpc.validate_map(c,s,J,Jr);
        offcenter=nmpc.offcenter(c,s);
        % 二つの非線形map実装を原点以外でも比較。中心Jacobianを流用しない。
        d=size(J,1);
        center=1e-4*cos((1:d).');
        errors=zeros(3,2);
        for j=1:3
            direction=sin((1:d).'*j);
            direction=direction/norm(direction);
            for k=1:2
                widths=[3e-6,1e-6];
                h=widths(k);
                a=nmpc.map(center+h*direction,c,s,'primary');
                b=nmpc.map(center-h*direction,c,s,'primary');
                ar=nmpc.map(center+h*direction,c,s,'independent');
                br=nmpc.map(center-h*direction,c,s,'independent');
                errors(j,k)=norm((a-b-ar+br)/(2*h))/max(1,norm((ar-br)/(2*h)));
            end
        end
        offcenterWhole=struct('center',center,'errors',errors,'passed',max(errors,[],'all')<=2e-5);
        assert(validation.passed&&offcenter.row.passed&&offcenterWhole.passed,'rk4study:Derivative','Derivative validation failed');
    end
    assert(validation.matrixError<=1e-9&&abs(radius-radiusIndependent)<=1e-9&&residual<=1e-10&&schurResidual<=1e-10, ...
        'rk4study:Spectrum','Independent matrix or spectral verification failed');
    summary=struct('delta',s.delta,'kind',s.kind,'dimension',size(J,1),'radius',radius, ...
        'independentRadius',radiusIndependent,'signedMargin',1-radius,'resolutionBudget',budget,'classification',classification, ...
        'dominantReal',real(lambda(index)),'dominantImag',imag(lambda(index)),'modalRatePerSecond',log(radius)/s.delta, ...
        'dominantCondition',condition,'eigenResidual',residual,'schurResidual',schurResidual,'spectralSetDistance',setDistance, ...
        'matrixError',validation.matrixError,'wholeMapError',validation.wholeMapError);
    record=struct('J',J,'Jr',Jr,'info',info,'independentInfo',independentInfo,'lambda',lambda,'independentLambda',independentLambda, ...
        'summary',summary,'validation',validation,'offcenter',offcenter,'offcenterWhole',offcenterWhole,'facts',c.facts,'S',c.S,'Pf',c.m.Pf);
end
