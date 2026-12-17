function cleanup=data_scope(folder)
    %DATA_SCOPE Allow data I/O in this explicitly requested proof directory only.
    assert(isfolder(folder),'portable:DataScope','Proof data directory must exist');
    assert(isempty(regexp(char(folder),'(^|[\\/])\.\.([\\/]|$)','once')),'portable:Path','Parent traversal is not allowed');
    folder=portable.explicit_path(folder);
    previous=portable.data_roots;
    portable.data_roots('set',[previous,{folder}]);
    restore=@portable.data_roots;
    cleanup=onCleanup(@()restore('set',previous));
end
