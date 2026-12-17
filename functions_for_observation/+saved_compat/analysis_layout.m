function a=analysis_layout(a)
    names={a.linear.name};
    if strcmp(a.schema,'configurable-analysis-v1')
        % Historical analyses put the two public cases in fixed row slots.
        [known,rows]=ismember(names,{'NONE','COMP'});
        assert(all(known),'experiment:SavedData','Unknown historical analysis row');
        a.cases=a.cases(rows,:);
    end
    a.config.figures.designs=intersect(a.config.figures.designs,names,'stable');
end
