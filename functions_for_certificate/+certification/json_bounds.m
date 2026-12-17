function result=json_bounds(value)
    %JSON_BOUNDS 数値表示と厳密有理数を分離してJSON化する。大行列はMATに保存。
    if isa(value,'sym')
        if isscalar(value)
            result=certification.record(value);
        else
            result=cell(size(value));
            for k=1:numel(value)

                result{k}=certification.record(value(k));
            end
        end
    elseif isstruct(value)
        result=value;
        for k=1:numel(value)
            for field=fieldnames(value).'

                result(k).(field{1})=certification.json_bounds(value(k).(field{1}));
            end
        end
    elseif iscell(value)
        result=cell(size(value));
        for k=1:numel(value)

            result{k}=certification.json_bounds(value{k});
        end
    else
        result=value;
    end
end
