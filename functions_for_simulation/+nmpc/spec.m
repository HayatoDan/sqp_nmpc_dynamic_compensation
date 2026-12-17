function s=spec(cfg,kind,alpha)
    % The label and design method never enter the mathematical specification.
    paper.check_config(cfg);
    kind=char(kind);
    switch kind
        case 'STATIC'
            validateattributes(alpha,{'double'},{'real','finite','scalar','positive'});
        case 'DYNAMIC'
            validateattributes(alpha,{'double'},{'real','finite','size',[1,4]});
            assert(alpha(1)>0&&alpha(2)~=0&&alpha(4)>0, ...
                'nmpc:AlphaRange','Dynamic realization requires positive alphaA and alphaD, and nonzero alphaB');
            dc=alpha(4)+(alpha(2)/alpha(1))*alpha(3);
            validateattributes(dc,{'double'},{'scalar','finite','positive'},'spec','DC gain');
        otherwise
            error('nmpc:Kind','Expected STATIC or DYNAMIC');
    end

    s=cfg;
    s.kind=kind;
    s.alpha=alpha;
end
