function [cases,files]=load_cases(folder,caseId,designs)
    %LOAD_CASES 読取りのみ。保存された物理量・設定・eventを使い、計算を再開しない。
    a=load(fullfile(folder,'result.mat'));
    result=a.result;
    if nargin<3, designs={}; end
    items=saved_compat.movie_inventory(result,designs);
    if nargin>=2&&~isempty(caseId), items=items(strcmp({items.scenarioID},caseId)); end
    if ~isempty(designs), assert(numel(items)==numel(designs),'monitor:SavedData','Requested scenario cases are absent'); end
    assert(~isempty(items),'monitor:SavedData','No saved cases selected');
    ids={items.savedID};
    files={fullfile(folder,'result.mat')};
    cases=cell(1,numel(ids));
    for k=1:numel(ids)
        file=fullfile(folder,'cases',[ids{k},'.mat']);
        saved=load(file);
        q=saved.q;
        if isfield(q,'name')
            assert(strcmp(q.name,items(k).design)&&strcmp(q.scenarioID,items(k).scenarioID), ...
                'monitor:SavedData','Saved case labels differ from the inventory');
        end
        q.name=items(k).design;
        q.scenarioID=items(k).scenarioID;
        assert(isfield(q,'physicalUnits')&&~isempty(q.fineTime),'monitor:SavedData','No actual observations');
        if ~isfield(q,'referenceValid')
            q.referenceValid=all(isfinite(q.fineStar),1);
        end
        if ~isfield(q,'eventRecords')
            q.eventRecords=struct([]);
            if ~strcmp(q.status,'COMPLETE')&&isfield(q.failure,'time')
                type='NUMERICAL_TERMINATION';
                if contains(q.status,'REFERENCE')
                    type='REFERENCE_VALIDITY_LOSS';
                elseif contains(q.status,'PLANT')
                    type='PHYSICAL_CONTACT';
                end
                q.eventRecords=struct('type',type,'detectedTime',q.failure.time,'transition','entry','source','historical saved failure');
            end
        end
        if ~isfield(q,'integrationStatus')
            q.integrationStatus='HISTORICAL_CENSOR';
            if strcmp(q.status,'COMPLETE'),q.integrationStatus='COMPLETED_WINDOW';
            end
        end
        cases{k}=struct('q',q,'id',ids{k});
        files{end+1}=file; %#ok<AGROW>
    end
end
