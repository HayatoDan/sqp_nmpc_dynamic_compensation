function items=inventory(folder)
    %INVENTORY 全ファイルを内容hashで固定。日時は同一性に使わない。
    scope=portable.data_scope(folder); %#ok<NASGU>
    files=dir(fullfile(folder,'**','*'));
    items=struct('path',{},'bytes',{},'sha256',{});
    for k=1:numel(files)
        if files(k).isdir
            continue;
        end
        file=fullfile(files(k).folder,files(k).name);
        name=strrep(file(numel(folder)+2:end),'\','/');
        items(end+1)=struct('path',name,'bytes',files(k).bytes,'sha256',portable.hash_file(file)); %#ok<AGROW>
    end
    [~,order]=sort({items.path});
    items=items(order);
end
