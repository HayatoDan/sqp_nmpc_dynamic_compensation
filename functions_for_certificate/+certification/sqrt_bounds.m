function [lower,upper]=sqrt_bounds(value)
    %SQRT_BOUNDS 厳密な平方比較で根号の端点を保証する。
    value=certification.f(value);
    assert(isAlways(value>=0));
    if isAlways(value==0)

        lower=sym(0);
        upper=sym(0);
        return;
    end
    exponent=floor(double(vpa(log(value)/log(sym(2)),20))/2);
    step=sym(2)^(exponent-160);
    integer=floor(sqrt(value/step^2));
    lower=integer*step;
    upper=lower;
    if ~isAlways(lower^2==value)

        upper=(integer+1)*step;
    end
    assert(isAlways(lower^2<=value)&&isAlways(upper^2>=value));
end
