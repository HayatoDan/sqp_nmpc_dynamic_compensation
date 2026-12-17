function info=source_info
    %SOURCE_INFO 実際の新ソースhashを保存。旧commitを現コードと呼ばない。
    root=portable.root;
    files=dir(fullfile(root,'**','*.m'));
    entries=struct('path',{},'sha256',{});
    for k=1:numel(files)
        file=fullfile(files(k).folder,files(k).name);
        relative=file(numel(root)+2:end);
        if any(startsWith(relative,strcat({'outputs','cache','tests'},filesep)))
            continue;
        end
        entries(end+1)=struct('path',file(numel(root)+2:end),'sha256',portable.hash_file(file)); %#ok<AGROW>
    end
    info=struct('packageVersion','paper-demonstration-v1','MATLAB',version,'files',entries, ...
        'solver','Original two-block finite ADMM;iteration count is in configuration','model','Single RK4;one shared delta;full delayed state', ...
        'coefficientScope','Stored binary constants interpreted as exact real constants;online roundoff/noise excluded');
end
