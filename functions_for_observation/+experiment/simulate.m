function [cases,caseIDs,seconds]=simulate(folder,c,flat,entries)
    timer=tic;
    parent=fullfile(folder,'cases');
    mkdir(parent);
    cases=struct('caseID',{},'savedID',{},'design',{},'scenario',{},'scenarioID',{},'status',{},'diagnostics',{}, ...
        'elapsedSeconds',{},'failureTime',{},'error',{});
    caseIDs={};
    scenarios=paper.scenarios(flat);
    indices=flat.scenarios;
    if isempty(indices), indices=1:numel(scenarios); end
    fprintf('Simulation: %d cases\n',numel(entries)*numel(indices));
    for entry=entries
        s=entry.spec;
        for j=indices
            clock=tic;
            sc=scenarios(j);
            savedID=[entry.name,'_',sc.id];
            item=struct('caseID',savedID,'savedID',savedID,'design',entry.name, ...
                'scenario',j,'scenarioID',sc.id,'status','FAILED','diagnostics','NOT_RUN','elapsedSeconds',0, ...
                'failureTime',0,'error',struct);
            if isempty(s)
                item.savedID='';
                item.status='SKIPPED_NO_REALIZATION';
                item.error=entry.error;
                cases(end+1)=item; %#ok<AGROW>
                continue;
            end
            try
                q=monitor.simulate(c,s,sc,observation_options);
                q.name=entry.name;
                q.scenarioID=sc.id;
                save(fullfile(parent,[savedID,'.mat']),'q','-v7.3');
                if ~isempty(q.fineTime), caseIDs{end+1}=savedID; end %#ok<AGROW>
                item.status=q.integrationStatus;
                item.failureTime=NaN;
                if isfield(q.failure,'time')
                    item.failureTime=q.failure.time;
                    item.error=struct('identifier',q.failure.identifier,'message',q.failure.message,'phase',q.failure.phase);
                end
                writetable(q.events,fullfile(parent,[savedID,'_events.csv']));
                trace=comp_design.trajectory(q,c,true);
                save(fullfile(parent,[savedID,'_diagnostics.mat']),'trace','-v7');
                item.diagnostics='SAVED';
            catch err
                item.error=experiment.error_info(err);
                if ~strcmp(item.status,'FAILED')
                    item.diagnostics='UNAVAILABLE';
                end
                problem=item; %#ok<NASGU>
                save(fullfile(parent,[savedID,'_failure.mat']),'problem','-v7');
            end
            item.elapsedSeconds=toc(clock);
            cases(end+1)=item; %#ok<AGROW>
            save(fullfile(folder,'case_checkpoint.mat'),'cases','caseIDs','-v7');
            fprintf('Simulation %s: %s / %s\n',item.caseID,item.status,item.diagnostics);
        end
    end
    seconds=toc(timer);
end
