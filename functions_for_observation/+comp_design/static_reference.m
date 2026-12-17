function selected=static_reference(entries,o)
    % Prefer an in-range resolved STATIC/AUTO result by radius, then gain and key.
    selected=[];
    ranked=struct('gain',{},'rho',{},'key',{});
    for item=entries
        if isempty(item.spec)||~strcmp(item.kind,'STATIC')||~strcmp(item.mode,'AUTO')
            continue
        end
        ranked(end+1)=struct('gain',item.spec.alpha,'rho',item.search.rho,'key',item.key); %#ok<AGROW>
    end
    if isempty(ranked), return; end
    T=struct2table(ranked);
    T.excluded=T.gain<max(o.AlphaDBounds(1),o.AlphaDCBounds(1))| ...
        T.gain>min(o.AlphaDBounds(2),o.AlphaDCBounds(2));
    T=sortrows(T,{'excluded','rho','gain','key'});
    selected=rmfield(table2struct(T(1,:)),'excluded');
end
