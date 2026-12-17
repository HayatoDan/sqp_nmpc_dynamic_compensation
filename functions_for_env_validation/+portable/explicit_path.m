function file=explicit_path(file,base)
    %EXPLICIT_PATH Resolve a user data path against MATLAB's actual current folder.
    assert((ischar(file)&&isrow(file))||(isstring(file)&&isscalar(file)),'portable:Path','Expected a scalar path');
    if nargin<2, base=pwd; end
    file=char(file);
    assert(isempty(regexp(file,'(^|[\\/])\.\.([\\/]|$)','once')),'portable:Path','Parent traversal is not allowed');
    object=javaObject('java.io.File',file);
    if ~object.isAbsolute()
        file=fullfile(base,file);
    end
    object=javaObject('java.io.File',file);
    file=char(object.getCanonicalPath());
end
