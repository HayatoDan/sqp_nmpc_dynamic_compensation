function wire=encode(value)
    %ENCODE 型・shape・全binary64 bitを保つ同一性表現。JSON丸めに依存しない。
    if isnumeric(value)
        assert(isa(value,'double')&&isreal(value),'cache:Encoding','Expected real double data');
        wire=['double[',sprintf('%d,',size(value)),']:',reshape(num2hex(full(value(:))).',1,[])];
    elseif islogical(value)
        wire=['logical[',sprintf('%d,',size(value)),']:',sprintf('%d',value(:))];
    elseif ischar(value)
        wire=['char:',sprintf('%d:',numel(value)),value];
    elseif isstruct(value)
        names=sort(fieldnames(value));
        wire=['struct[',sprintf('%d,',size(value)),']:'];
        for k=1:numel(value)
            for j=1:numel(names)
                wire=[wire,certificate_cache.encode(names{j}),certificate_cache.encode(value(k).(names{j}))]; %#ok<AGROW>
            end
        end
    elseif iscell(value)
        wire=['cell[',sprintf('%d,',size(value)),']:'];
        for k=1:numel(value)
            wire=[wire,certificate_cache.encode(value{k})]; %#ok<AGROW>
        end
    else
        error('cache:Encoding','Unsupported identity type:%s',class(value));
    end
end
