function q=f(value)
    %F binary64係数を表示丸めせず厳密有理数として読む。
    if isa(value,'sym')
        q=value;
    elseif isa(value,'double')
        q=sym(value,'f');
    else
        q=sym(value);
    end
end
