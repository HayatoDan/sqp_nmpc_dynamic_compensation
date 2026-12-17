function [r,linear,entries]=legacy(r,linear,design)
    % Read-only view of Task305--308 data. Original MAT contents stay intact.
    assert(strcmp(r.schema,'configurable-experiment-v1'),'experiment:SavedData','Unknown experiment schema');
    entries=repmat(struct('name','','search',[]),1,numel(linear));
    names={linear.name};
    for k=1:numel(linear)
        l=linear(k);
        kind='STATIC';
        alpha=[];
        entries(k).name=l.name;
        if strcmp(l.internalName,'LEAD')
            kind='DYNAMIC';
            if isfield(l.realization,'beta')
                a=1/l.realization.Tp;
                alpha=[a,a*l.realization.beta,1-l.realization.r,l.realization.beta*l.realization.r];
            end
            if isfield(design,'search'), entries(k).search=design.search; end
        elseif isfield(r.configuration,'beta')
            alpha=r.configuration.beta;
        end
        linear(k).kind=kind;
        linear(k).frequency=struct;
        if ~isempty(alpha)
            targets=[];
            baseline=find(strcmp(names,'NONE')&strcmp({linear.status},'COMPLETE'),1);
            if ~isempty(baseline), targets=[linear(baseline).modes.oscillatory.omega]; end
            linear(k).frequency=comp_design.frequency(struct('kind',kind,'alpha',alpha,'tauS',r.configuration.tauS),targets);
        end
    end
    for k=1:numel(r.cases)
        r.cases(k).scenarioID=sprintf('P%02d',r.cases(k).scenario);
    end
    receipts=repmat(struct('name','','receipt',struct('status','NOT_RECORDED')),1,numel(linear));
    for k=1:numel(linear)
        receipts(k).name=linear(k).name;
        if strcmp(linear(k).internalName,'LEAD'), receipts(k).receipt=r.certificate; end
    end
    r.certificate=receipts;
end
