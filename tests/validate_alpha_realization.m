function checks=validate_alpha_realization
    cleanup=paper_demonstration_proof.environment; %#ok<NASGU>
    [flat,~]=experiment.configuration(configuration);
    flat.fullValidation=true;
    c=nmpc.context(flat);
    cases={[.25,1.5,-.08333333333333333,2],[1,.5,.3,.8],[1,-.5,0,1],1.2629526116461038};
    errors=zeros(numel(cases),4);
    for k=1:numel(cases)
        a=cases{k};
        dynamic=numel(a)>1;
        kinds={'STATIC','DYNAMIC'};
        s=nmpc.spec(flat,kinds{1+dynamic},a);
        x=1e-5*sin((1:2+c.p*(1+dynamic)).');
        d=1e-4*cos((1:c.p).');
        [primary,~,~]=nmpc.flow(x,d,c,s,'primary');
        [independent,~,~]=nmpc.flow(x,d,c,s,'independent');
        errors(k,1)=norm(primary-independent,inf);
        record=paper.spectrum(c,s,flat);
        errors(k,2)=record.validation.matrixError;
        errors(k,3)=max(record.offcenterWhole.errors,[],'all');
        w=[.01,1,100];
        f=comp_design.frequency(s,w);
        expected=a(end)+zeros(size(w));
        if dynamic, expected=expected+a(2)*a(3)./(s.tauS*1i*w+a(1)); end
        errors(k,4)=max(abs(f.targetGainDB-20*log10(abs(expected))));
        assert(size(record.J,1)==c.facts.staticDimension+dynamic*c.p);
    end
    assert(max(errors(:,1))<1e-11&&max(errors(:,2))<1e-9&&max(errors(:,3))<2e-5&&max(errors(:,4))<1e-12);

    % Independent similarity check with the physical generators of an old
    % non-unit gain example. Only the compensator-state coordinates change.
    a=cases{1};
    oldDC=1.5;
    oldRatio=4/3;
    chiScale=(a(2)/a(1))/oldDC;
    old=[0,1-oldRatio,oldRatio*oldDC;0,-a(1),a(1)*oldDC;0,0,0]/flat.tauS;
    new=[0,a(3),a(4);0,-a(1),a(2);0,0,0]/flat.tauS;
    T=diag([1,chiScale,1]);
    similarity=norm(expm(flat.delta*new)*T-T*expm(flat.delta*old),inf);
    assert(similarity<1e-14);
    checks=struct('errors',errors,'stateScaleNewPerOld',chiScale,'nonunitHeldSimilarityError',similarity);
end
