function records=linear_analysis(c,flat,entries)
    t=paper_output.coordinates(c);
    empty=struct('name','','kind','','status','NUMERICAL_FAILURE','error',struct, ...
        'record',[],'matrix',[],'transform',[],'lambda',[],'radius',NaN,'classification','UNAVAILABLE', ...
        'modes',[],'nearEigenvalues',[],'realization',struct,'frequency',struct,'elapsedSeconds',0);
    records=repmat(empty,1,numel(entries));
    for k=1:numel(records)
        timer=tic;
        a=empty;
        item=entries(k);
        a.name=item.name;
        a.kind=item.kind;
        a.realization=item.alpha;
        if isempty(item.spec)
            a.status='SKIPPED_NO_REALIZATION';
            a.error=item.error;
            records(k)=a;
            continue;
        end
        comp=strcmp(item.kind,'DYNAMIC');
        try
            a.record=paper.spectrum(c,item.spec,flat);
            a.transform=paper_output.augmented(t,comp);
            a.matrix=a.transform*a.record.J/a.transform;
            a.lambda=eig(a.matrix);
            a.radius=max(abs(a.lambda));
            assert(abs(a.radius-a.record.summary.radius)<=1e-8,'experiment:CoordinateSpectrum','Physical-coordinate spectrum differs');
            a.classification=a.record.summary.classification;
            a.modes=comp_design.modes(a.lambda,flat.delta);
            [~,order]=sort(abs(a.lambda),'descend');
            a.nearEigenvalues=a.lambda(order(abs(a.lambda(order))>=a.radius-.01));
            a.frequency=comp_design.frequency(item.spec,[a.modes.oscillatory.omega]);
            a.status='COMPLETE';
            fprintf('Spectral radius (%s): %.12g (%s)\n',a.name,a.radius,a.classification);
        catch err
            a.error=experiment.error_info(err);
            fprintf(2,'Spectrum (%s): %s\n',a.name,err.message);
        end
        a.elapsedSeconds=toc(timer);
        records(k)=a;
    end
end
