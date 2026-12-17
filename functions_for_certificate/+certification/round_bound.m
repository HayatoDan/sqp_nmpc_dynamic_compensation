function q=round_bound(value,upper,bits)
    %ROUND_BOUND 非負有理数を外向きdyadicで丸める。近似は冪の初期推定だけ。
    if nargin<3

        bits=160;
    end
    value=certification.f(value);
    assert(isAlways(value>=0));
    if isAlways(value==0)

        q=sym(0);
        return;
    end
    exponent=floor(double(vpa(log(value)/log(sym(2)),20)));
    while isAlways(value<sym(2)^exponent)

        exponent=exponent-1;
    end
    while isAlways(value>=sym(2)^(exponent+1))

        exponent=exponent+1;
    end
    step=sym(2)^(exponent-bits+1);
    if upper

        q=ceil(value/step)*step;
    else
        q=floor(value/step)*step;
    end
end
