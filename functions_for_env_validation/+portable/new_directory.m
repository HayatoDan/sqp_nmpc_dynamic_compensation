function folder=new_directory(parent,label)
    parent=portable.guard(parent,'output-parent');
    if ~isfolder(parent)
        mkdir(parent);
    end
    token=char(java.util.UUID.randomUUID());
    folder=portable.guard(fullfile(parent,[label,'_',token(1:12)]),'mkdir');
    assert(~isfolder(folder),'portable:Overwrite','Run directory already exists');
    mkdir(folder);
end
