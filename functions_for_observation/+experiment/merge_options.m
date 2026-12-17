function out=merge_options(defaults,overrides)
    assert(isstruct(overrides)&&isscalar(overrides),'experiment:Options','Options must be a scalar struct');
    out=defaults;
    for field=fieldnames(overrides).'
        name=field{1};
        assert(isfield(defaults,name),'experiment:Options','Unknown option: %s',name);
        if isstruct(defaults.(name))
            out.(name)=experiment.merge_options(defaults.(name),overrides.(name));
        else
            out.(name)=overrides.(name);
        end
    end
end
