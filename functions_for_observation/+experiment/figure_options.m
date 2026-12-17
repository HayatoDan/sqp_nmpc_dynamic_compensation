function [o,style]=figure_options(defaults,style,overrides)
    % Style is editable at plot time, alongside selection and time range.
    if isfield(overrides,'style')
        style=experiment.merge_options(style,overrides.style);
        overrides=rmfield(overrides,'style');
    end
    o=experiment.merge_options(defaults,overrides);
    allowed={'physical','errors','sum','spectrum','bode','contours','linear','sweep','modes','envelope'};
    assert(iscellstr(o.types)&&all(ismember(o.types,allowed)),'experiment:Figures','Unknown figure types');
    assert(iscellstr(o.designs),'experiment:Figures','Unknown designs');
    if ~isempty(o.scenarios)
        validateattributes(o.scenarios,{'double'},{'row','integer','positive','finite'});
    end
    if ~isempty(o.timeWindow)
        validateattributes(o.timeWindow,{'double'},{'row','numel',2,'increasing','finite','nonnegative'});
    end
    assert(iscellstr(style.formats)&&~isempty(style.formats)&&all(ismember(style.formats,{'fig','pdf','png'})), ...
        'experiment:Figures','Formats must be fig, pdf or png');
    style.visible=validatestring(style.visible,{'on','off'});
    for field={'fontSize','lineWidth','widthCm','dpi'}
        validateattributes(style.(field{1}),{'double'},{'scalar','real','finite','positive'});
    end
end
