function roots=data_roots(action,value)
    %DATA_ROOTS Explicit,temporary data roots;never a source lookup path.
    persistent current
    if isempty(current)
        current={};
    end
    if nargin>0&&strcmp(action,'set')
        current=value;
    end
    roots=current;
end
