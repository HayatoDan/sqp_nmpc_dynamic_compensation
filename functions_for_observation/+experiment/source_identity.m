function source=source_identity(patterns)
    root=portable.root;
    paths={};
    for k=1:numel(patterns)
        matches=dir(fullfile(root,patterns{k}));
        matches=matches(~[matches.isdir]);
        paths=[paths,fullfile({matches.folder},{matches.name})]; %#ok<AGROW>
    end
    paths=unique(paths);
    source=struct('path',{},'sha256',{});
    for k=1:numel(paths)
        source(k)=struct('path',strrep(paths{k}(numel(root)+2:end),'\','/'), ...
            'sha256',portable.hash_file(paths{k}));
    end
end
