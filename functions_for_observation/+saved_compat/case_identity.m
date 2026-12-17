function yes=case_identity(q,item,linear)
    if isfield(linear,'internalName')
        yes=strcmp(q.spec.design,linear.internalName);
    else
        yes=strcmp(q.name,item.design)&&strcmp(q.spec.kind,linear.kind)&& ...
            isequal(q.spec.alpha,cell2mat(struct2cell(linear.realization)).')&&strcmp(q.scenarioID,item.scenarioID);
    end
end
