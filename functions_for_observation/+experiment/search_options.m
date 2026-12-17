function o=search_options(a,kind)
    if nargin==2&&strcmp(kind,'STATIC')
        o=rmfield(a,{'alphaD_range','cacheMode'});
        o.AlphaDBounds=a.alphaD_range;
        return
    end
    o=rmfield(a,{'alphaA_range','alphaD_range','alphaDC_range','cacheMode'});
    o.AlphaDCBounds=a.alphaDC_range;
    if ~isfield(o,'ReferencePoints'), o.ReferencePoints=zeros(0,3); end
    o.AlphaABounds=a.alphaA_range;
    o.AlphaDBounds=a.alphaD_range;
end
