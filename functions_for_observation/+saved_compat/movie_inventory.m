function items=movie_inventory(result,requested)
    if isfield(result,'cases')&&isstruct(result.cases)&&isfield(result.cases,'savedID')
        items=result.cases;
        items=items(ismember({items.savedID},result.caseIDs));
        if strcmp(result.schema,'configurable-experiment-v1')
            for k=1:numel(items)
                items(k).scenarioID=sprintf('P%02d',items(k).scenario);
            end
            requested(strcmp(requested,'LEAD'))={'COMP'};
        end
    else
        if isfield(result,'caseIDs')
            ids=result.caseIDs;
        else
            ids=cellstr(result.metrics.caseID);
        end
        items=repmat(struct('design','','scenarioID','','savedID',''),1,numel(ids));
        for k=1:numel(ids)
            parts=regexp(ids{k},'^(.*)_(P[0-9]+)$','tokens','once');
            assert(numel(parts)==2,'monitor:SavedData','Unrecognized historical case ID');
            items(k)=struct('design',parts{1},'scenarioID',parts{2},'savedID',ids{k});
        end
        requested(strcmp(requested,'COMP'))={'LEAD'};
    end
    if ~isempty(requested)
        items=items(ismember({items.design},requested));
        assert(all(ismember(requested,{items.design})),'monitor:SavedData','Requested saved compensator absent');
    end
end
