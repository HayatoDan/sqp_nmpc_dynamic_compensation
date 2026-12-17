function file=guard(file,action)
    %GUARD All package-owned data I/O must remain under the canonical package root.
    if nargin<2
        action='access';
    end
    file=char(file);
    root=portable.root;
    assert(isempty(regexp(file,'(^|[\\/])\.\.([\\/]|$)','once')), ...
        'portable:Path','Parent traversal is not allowed');
    obj=javaObject('java.io.File',file);
    if ~obj.isAbsolute()
        file=fullfile(root,file);
        obj=javaObject('java.io.File',file);
    end
    file=char(obj.getCanonicalPath());
    obj=javaObject('java.io.File',root);
    base=char(obj.getCanonicalPath());
    allowed=strcmpi(file,base)||startsWith(lower(file),lower([base,filesep]));
    % Only explicitly scoped proof-data roots extend I/O;source still resolves at root.
    for scoped=portable.data_roots
        allowed=allowed||strcmpi(file,scoped{1})||startsWith(lower(file),lower([scoped{1},filesep]));
    end
    assert(allowed,'portable:Path','Data is outside package or explicit proof scope: %s',file);
    portable.io_log('append',struct('action',action,'path',file));
end
