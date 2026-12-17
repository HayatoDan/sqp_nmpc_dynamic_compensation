function a=analyze(folder,out,cfg,o)
    timer=tic;
    loaded=load(fullfile(folder,'result.mat'),'result');
    r=loaded.result;
    l=load(fullfile(folder,'linear_analysis.mat'),'linear');
    c=load(fullfile(folder,'context.mat'),'c');

    if ~strcmp(r.schema,'named-alpha-experiment-v2')
        [r,l.linear]=saved_compat.legacy(r,l.linear,struct);
    end

    labels={l.linear.name};
    cases=cell(numel(labels),size(cfg.initialConditions,2));
    outcomes=r.cases;
    rows={};
    modes={};

    for k=1:numel(outcomes)
        item=outcomes(k);
        kind=find(strcmp(labels,item.design));
        index=find(strcmp({l.linear.name},item.design));
        try
            assert(strcmp(item.diagnostics,'SAVED'),'experiment:SavedDiagnostics','Saved case diagnostics unavailable (%s)',item.diagnostics);
            assert(isscalar(index)&&strcmp(l.linear(index).status,'COMPLETE'), ...
                'experiment:SavedMatrix','A complete stored linear map is required');
            linear=l.linear(index);
            qFile=fullfile(folder,'cases',[item.savedID,'.mat']);
            q=load(qFile,'q');
            saved=load(fullfile(folder,'cases',[item.savedID,'_diagnostics.mat']),'trace');
            assert(saved_compat.case_identity(q.q,item,linear)&&strcmp(q.q.modelHash,c.c.modelHash)&& ...
                isequal(q.q.scenario.x0,r.configuration.Sx\cfg.initialConditions(:,item.scenario)), ...
                'experiment:SavedIdentity','Case configuration does not match the saved model or scenario');
            q.q.name=item.design;
            data=response.evaluate(q.q,c.c,linear.transform,linear.matrix,o,saved.trace);
            data.label=item.design;
            data.theory=linear.modes.dominant;
            data.envelope=envelope(data,linear.radius,cfg.delta);
            cases{kind,item.scenario}=data;
            witness=struct('radius',NaN);
            receipt=r.certificate(strcmp({r.certificate.name},item.design)).receipt;
            if strcmp(receipt.status,'VERIFIED'), witness.radius=receipt.physicalRadius; end
            rows{end+1}=response.case_row(data,witness); %#ok<AGROW>
            modes{end+1}=response.mode_row(data); %#ok<AGROW>
            outcomes(k).analysisStatus='COMPLETE';
        catch err
            outcomes(k).analysisStatus='UNAVAILABLE';
            outcomes(k).analysisReason=experiment.error_info(err);
        end
    end

    spectra=l.linear;
    for k=1:numel(spectra)
        z=spectra(k).nearEigenvalues;
        spectra(k).nearModes=table(real(z),imag(z),abs(z),abs(angle(z))/cfg.delta,log(abs(z))/cfg.delta, ...
            'VariableNames',{'real','imaginary','radius','angularFrequency','exponent'});
    end

    a=struct('schema','named-alpha-analysis-v2','experimentSHA256',portable.hash_file(fullfile(folder,'result.mat')), ...
        'config',cfg,'options',o,'cases',{cases},'outcomes',outcomes,'linear',spectra, ...
        'certificate',r.certificate,'elapsedSeconds',toc(timer));
    save(fullfile(out,'response_analysis.mat'),'a','-v7');
    if ~isempty(rows)
        writetable(struct2table([rows{:}]),fullfile(out,'sweep_table.csv'));
        writetable(struct2table([modes{:}]),fullfile(out,'mode_table.csv'));
    end
    for k=1:numel(spectra)
        writetable(spectra(k).nearModes,fullfile(out,[spectra(k).name,'_near_modes.csv']));
    end
    portable.write_json(fullfile(out,'analysis_summary.json'),struct('schema',a.schema,'options',o, ...
        'outcomes',outcomes,'experimentSHA256',a.experimentSHA256,'elapsedSeconds',a.elapsedSeconds));
end

function e=envelope(a,radius,delta)
    e=struct('status','UNAVAILABLE','time',[],'bound',[],'slope',NaN, ...
        'logPrefactor',NaN,'scope','Finite observed sample prefix only');
    keep=isfinite(a.E(4,:));
    if ~any(keep)||radius<=0||~isfinite(radius), return; end
    e.time=a.sampleTime(keep);
    e.slope=log(radius)/delta;
    dt=e.time-e.time(1);
    values=a.E(4,keep);
    e.logPrefactor=max(log(values)-e.slope*dt);
    e.bound=max(values,exp(e.logPrefactor+e.slope*dt));
    e.status='OBSERVED_ENVELOPE';
end
