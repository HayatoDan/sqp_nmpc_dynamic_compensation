function r=record(value)
    %RECORD 機械可読な厳密分子/分母と、表示用近似値を分離する。
    value=certification.f(value);
    [n,d]=numden(value);
    r=struct('numerator',char(n),'denominator',char(d),'scientific',char(vpa(value,20)), ...
        'approx',double(value));
end
